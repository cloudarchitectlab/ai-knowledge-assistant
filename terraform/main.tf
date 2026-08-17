terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }

    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "knowledge_source" {
  bucket = "${var.project_name}-knowledge-${random_id.bucket_suffix.hex}"

  tags = {
    Project     = "CAL-003"
    Environment = "lab"
    ManagedBy   = "Terraform"
    Purpose     = "ai-knowledge-source"
  }
}

resource "aws_s3_bucket_public_access_block" "knowledge_source" {
  bucket = aws_s3_bucket.knowledge_source.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "knowledge_source" {
  bucket = aws_s3_bucket.knowledge_source.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "knowledge_source" {
  bucket = aws_s3_bucket.knowledge_source.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3vectors_vector_bucket" "knowledge_vectors" {
  vector_bucket_name = "${var.project_name}-vectors-${random_id.bucket_suffix.hex}"
}

resource "aws_s3vectors_index" "knowledge_index" {
  vector_bucket_name = aws_s3vectors_vector_bucket.knowledge_vectors.vector_bucket_name
  index_name         = "cal-003-knowledge-index"

  data_type       = "float32"
  dimension       = 1024
  distance_metric = "cosine"

  metadata_configuration {
    non_filterable_metadata_keys = [
      "AMAZON_BEDROCK_METADATA",
      "AMAZON_BEDROCK_TEXT"
    ]
  }
}

data "aws_caller_identity" "current" {}

resource "aws_iam_role" "bedrock_knowledge_base" {
  name = "${var.project_name}-bedrock-kb-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "bedrock.amazonaws.com"
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
        }
      }
    ]
  })

  tags = {
    Project     = "CAL-003"
    Environment = "lab"
    ManagedBy   = "Terraform"
    Purpose     = "bedrock-knowledge-base"
  }
}

resource "aws_iam_role_policy" "bedrock_knowledge_base" {
  name = "${var.project_name}-bedrock-kb-policy"
  role = aws_iam_role.bedrock_knowledge_base.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadKnowledgeSource"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.knowledge_source.arn,
          "${aws_s3_bucket.knowledge_source.arn}/*"
        ]
      },
      {
        Sid    = "InvokeEmbeddingModel"
        Effect = "Allow"
        Action = [
          "bedrock:InvokeModel"
        ]
        Resource = "arn:aws:bedrock:${var.aws_region}::foundation-model/amazon.titan-embed-text-v2:0"
      },
      {
        Sid    = "AccessVectorIndex"
        Effect = "Allow"
        Action = [
          "s3vectors:GetIndex",
          "s3vectors:QueryVectors",
          "s3vectors:PutVectors",
          "s3vectors:GetVectors",
          "s3vectors:DeleteVectors"
        ]
        Resource = aws_s3vectors_index.knowledge_index.index_arn
      }
    ]
  })
}

resource "aws_bedrockagent_knowledge_base" "cal_knowledge" {
  name     = "${var.project_name}-knowledge-base"
  role_arn = aws_iam_role.bedrock_knowledge_base.arn

  knowledge_base_configuration {
    type = "VECTOR"

    vector_knowledge_base_configuration {
      embedding_model_arn = "arn:aws:bedrock:${var.aws_region}::foundation-model/amazon.titan-embed-text-v2:0"
    }
  }

  storage_configuration {
    type = "S3_VECTORS"

    s3_vectors_configuration {
      index_arn = aws_s3vectors_index.knowledge_index.index_arn
    }
  }

  tags = {
    Project     = "CAL-003"
    Environment = "lab"
    ManagedBy   = "Terraform"
    Purpose     = "cal-knowledge-base"
  }
}

resource "aws_bedrockagent_data_source" "cal_documents" {
  name              = "${var.project_name}-documents"
  knowledge_base_id = aws_bedrockagent_knowledge_base.cal_knowledge.id

  data_source_configuration {
    type = "S3"

    s3_configuration {
      bucket_arn = aws_s3_bucket.knowledge_source.arn

      inclusion_prefixes = [
        "knowledge/"
      ]
    }
  }

  vector_ingestion_configuration {
    chunking_configuration {
      chunking_strategy = "FIXED_SIZE"

      fixed_size_chunking_configuration {
        max_tokens         = 300
        overlap_percentage = 20
      }
    }
  }
}