# Security Design

## 1. Purpose

This document defines the security architecture and controls implemented for CAL-003 — AI Knowledge Assistant.

CAL-003 implements a managed Retrieval-Augmented Generation (RAG) architecture using Amazon Bedrock Knowledge Bases, Amazon S3, Amazon S3 Vectors, and managed foundation models.

The security design focuses on:

- Protection of the CAL knowledge corpus
- Least-privilege service access
- Knowledge integrity and authority
- Protection of data at rest
- Auditability of AWS service activity
- Prevention of unsupported or lower-authority knowledge from influencing governed responses
- Protection of sensitive information in public artifacts

CAL-003 is a personal learning and portfolio workload and does not process production customer data.

---

## 2. Security Objectives

The CAL-003 architecture is designed to:

1. Prevent public access to the knowledge corpus.
2. Encrypt stored knowledge at rest.
3. Restrict the Bedrock Knowledge Base to only the AWS resources required by the workload.
4. Restrict the Knowledge Base execution role to the required embedding model.
5. Restrict vector operations to the CAL-003 vector index.
6. Preserve knowledge-source metadata used for governance and retrieval filtering.
7. Prevent lower-authority knowledge from influencing responses when authority-constrained retrieval is required.
8. Provide AWS API-level auditability.
9. Avoid unnecessary persistence of model prompts and responses.
10. Prevent sensitive AWS environment information from being exposed through public CAL artifacts.

---

## 3. Data Classification

The CAL-003 knowledge corpus consists of intentionally selected Cloud Architect Lab documentation.

The corpus may contain:

- CAL engineering standards
- Requirements
- Architecture documentation
- Network and security designs
- Architecture Decision Records
- Decision logs
- Validation documentation
- Lessons learned
- Case-study implementation guidance

Production customer data, employer-specific information, credentials, secrets, and confidential production architecture are outside the approved corpus.

Only intentionally selected CAL documentation should be ingested into the Knowledge Base.

---

## 4. Knowledge Source Protection

Amazon S3 provides the authoritative document storage layer for the CAL-003 Knowledge Base.

The deployed S3 bucket implements:

- S3 Block Public Access
- SSE-S3 server-side encryption using AES-256
- S3 Versioning
- Blocking of SSE-C writes

All four S3 Block Public Access controls are enabled:

- Block Public ACLs
- Ignore Public ACLs
- Block Public Policies
- Restrict Public Buckets

The knowledge corpus is therefore not intended to be publicly accessible directly through Amazon S3.

S3 Versioning provides recovery capability if source documents are overwritten or deleted.

---

## 5. Encryption

### 5.1 Knowledge Corpus

Knowledge-source objects stored in Amazon S3 are encrypted at rest using SSE-S3 with AES-256.

AWS-managed S3 encryption was selected because CAL-003 does not require customer-managed encryption keys for its current personal-lab threat model.

Introducing a customer-managed AWS KMS key would add key-management policy, operational complexity, and potential cost without providing a material benefit for the current workload.

A future workload containing regulated, confidential, or organizational data should independently evaluate whether customer-managed KMS keys are required.

### 5.2 Managed AI and Vector Services

CAL-003 relies on AWS-managed security capabilities for the managed Bedrock and S3 Vectors components of the architecture.

No application-managed cryptographic keys are introduced by CAL-003.

---

## 6. Identity and Access Management

Amazon Bedrock accesses the CAL-003 knowledge architecture through a dedicated IAM execution role.

The role has no AWS-managed policies attached.

A single CAL-specific inline policy grants only the permissions required for Knowledge Base operation.

### 6.1 Knowledge Source Access

The execution role can:

- List the CAL-003 knowledge bucket
- Read objects from the CAL-003 knowledge bucket

The role does not receive general S3 administrative permissions or write access to the source corpus.

### 6.2 Embedding Model Access

The execution role can invoke Amazon Titan Text Embeddings V2.

Model access is restricted to the embedding model required by the Knowledge Base rather than allowing invocation of arbitrary Bedrock foundation models.

### 6.3 Vector Index Access

The execution role can perform the vector operations required for ingestion, synchronization, and retrieval:

- Get index information
- Query vectors
- Put vectors
- Get vectors
- Delete vectors

These permissions are restricted to the CAL-003 S3 Vectors index.

Vector write and delete permissions are required because Knowledge Base synchronization must update the vector index when source documents change.

---

## 7. Service-Role Trust

The Knowledge Base execution role trusts the Amazon Bedrock service principal:

`bedrock.amazonaws.com`

The trust relationship permits `sts:AssumeRole` and is constrained using `aws:SourceAccount`.

This prevents the role from being generally assumable by unrelated AWS services or principals.

---

## 8. Knowledge Authority and Integrity

CAL-003 treats knowledge authority as a security and governance concern rather than relying exclusively on semantic similarity.

Knowledge-source metadata identifies characteristics including:

- Authority class
- Document type
- Approval status
- Case study
- Knowledge domain

Authority classes distinguish different forms of CAL knowledge, including normative standards, architectural decisions, descriptive documentation, and informational material.

Metadata filtering can constrain the documents eligible for retrieval before retrieved context reaches the generation model.

This provides an enforcement mechanism independent of the model's ability to interpret conflicting documents.

### 8.1 Adversarial Validation

CAL-003 intentionally introduced a lower-authority draft document containing incorrect guidance that contradicted an approved CAL standard.

Unfiltered semantic retrieval ranked the incorrect document above the approved standard because the draft was more semantically similar to the test question.

The generation model successfully recognized the conflict and favored the approved standard.

However, relying on model interpretation alone would not provide deterministic knowledge governance.

When retrieval was constrained to:

`authority_class = normative`

the lower-authority document was excluded from the retrieved context entirely.

This demonstrated that:

**Semantic relevance determines similarity. Knowledge governance determines eligibility.**

CAL-003 therefore treats metadata-based retrieval constraints as the appropriate mechanism when a response must be limited to a specific authority class.

---

## 9. Grounded Generation

CAL-003 uses Retrieval-Augmented Generation so that CAL-specific responses are based on retrieved knowledge rather than relying exclusively on foundation-model pretrained knowledge.

Generated responses were validated across:

- Normative standards
- Architectural decisions
- Descriptive case-study documentation
- Unsupported questions
- Conflicting knowledge
- Authority-constrained retrieval

Generated responses include source attribution through the citation information returned by Amazon Bedrock Knowledge Bases.

Unsupported-question testing demonstrated that the system can identify when the knowledge corpus does not contain sufficient information rather than inventing undocumented CAL facts.

---

## 10. Auditability and Logging

AWS CloudTrail provides API-level auditability for CAL-003 Bedrock activity.

Observed CloudTrail events included:

- `GetKnowledgeBase`
- `InvokeModel`
- `Converse`
- `GetInferenceProfile`

CloudTrail also exposed invocation metadata such as model usage, inference region, and token counts.

### 10.1 Model Invocation Logging

Detailed Bedrock model invocation logging was not enabled for CAL-003.

No dedicated `/aws/bedrock` CloudWatch log group was present during security validation.

CAL-003 therefore does not claim persistent logging of:

- User prompts
- Retrieved context
- Generated responses

This is an intentional documented limitation of the current personal-lab implementation.

Detailed model invocation logging could improve observability, troubleshooting, security investigation, and evaluation in a larger production architecture.

It would also persist additional AI interaction data and therefore introduce additional privacy, data-retention, access-control, and cost considerations.

---

## 11. Sensitive Information and Publication Security

CAL-003 is intended for public portfolio publication.

Public documentation, screenshots, validation evidence, and repository content must therefore be reviewed before publication.

Public artifacts must not expose:

- AWS account IDs
- Credentials or secret keys
- Access tokens
- IAM access key IDs
- Unnecessary IAM user or role ARNs
- Knowledge Base identifiers
- VPC endpoint identifiers
- Source IP addresses
- Internal request or event identifiers
- Employer or customer-specific information
- Private production infrastructure information

Environment-specific values should be redacted or replaced with neutral examples where they are not necessary to explain the architecture.

Artifact sanitization is a required publication control.

---

## 12. Security Limitations

CAL-003 intentionally does not implement every control that could be appropriate for a production enterprise AI workload.

Current limitations include:

- No customer-managed AWS KMS keys
- No detailed Bedrock model invocation logging
- No application authentication layer
- No end-user authorization model
- No multi-user access controls
- No production data-loss-prevention system
- No automated sensitive-data classification pipeline
- No dedicated security monitoring or alerting workflow

These controls are outside the scope of the current personal-lab Knowledge Assistant.

Their absence must not be interpreted as a recommendation for production AI architectures.

---

## 13. Security Validation

Security validation confirmed:

| Control | Result |
|---|---|
| S3 public-access protection | PASS |
| S3 encryption at rest | PASS |
| S3 versioning | PASS |
| Knowledge Base least-privilege IAM | PASS |
| Bedrock service-role trust | PASS |
| CloudTrail API auditability | PASS |
| Detailed model invocation logging | NOT IMPLEMENTED |
| Authority-constrained retrieval | PASS |
| Public artifact sanitization | REQUIRED AT PUBLICATION |

Detailed validation evidence is maintained in `validation.md`.

---

## 14. Security Design Summary

CAL-003 uses managed AWS security controls, least-privilege IAM, protected knowledge storage, metadata-based knowledge governance, grounded generation, source attribution, and API-level auditability to provide an appropriate security baseline for the case-study workload.

The architecture deliberately distinguishes between model intelligence and architectural enforcement.

The generation model demonstrated that it could identify and correctly resolve conflicting knowledge during testing. CAL-003 does not depend on that behavior when authoritative retrieval is required. Metadata filtering constrains the eligible knowledge before generation occurs.

This principle is central to the CAL-003 security model:

> **Do not rely on the model to enforce a control that the architecture can enforce before the model is invoked.**