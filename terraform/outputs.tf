output "knowledge_bucket_name" {
  description = "S3 bucket containing the approved CAL knowledge corpus."
  value       = aws_s3_bucket.knowledge_source.bucket
}

output "knowledge_bucket_arn" {
  description = "ARN of the CAL-003 knowledge-source bucket."
  value       = aws_s3_bucket.knowledge_source.arn
}

output "vector_bucket_name" {
  description = "Name of the S3 Vectors bucket used for CAL-003 embeddings"
  value       = aws_s3vectors_vector_bucket.knowledge_vectors.vector_bucket_name
}

output "vector_bucket_arn" {
  description = "ARN of the S3 Vectors bucket used for CAL-003 embeddings"
  value       = aws_s3vectors_vector_bucket.knowledge_vectors.vector_bucket_arn
}

output "vector_index_name" {
  description = "Name of the S3 Vectors index used by the Bedrock Knowledge Base"
  value       = aws_s3vectors_index.knowledge_index.index_name
}

output "vector_index_arn" {
  description = "ARN of the S3 Vectors index used by the Bedrock Knowledge Base"
  value       = aws_s3vectors_index.knowledge_index.index_arn
}
