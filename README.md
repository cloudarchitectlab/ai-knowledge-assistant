# CAL-003 — AI Knowledge Assistant

## Overview

CAL-003 builds a Retrieval-Augmented Generation (RAG) system that allows an AI model to retrieve and explain knowledge from the Cloud Architect Lab engineering portfolio.

The project turns documentation produced by Cloud Architect Lab case studies and CAL engineering standards into a governed, searchable AI knowledge source.

Instead of relying only on information contained in a foundation model, the system retrieves relevant evidence from the Cloud Architect Lab knowledge base and uses that evidence to produce grounded responses with source attribution.

The capability is intentionally focused:

> **AI retrieves and explains Cloud Architect Lab knowledge.**

CAL-003 establishes the knowledge, retrieval, governance, evaluation, and security foundation for future systems that can evaluate architecture, recommend engineering changes, generate infrastructure, and validate conformance.

---

## Engineering Objective

Cloud Architect Lab produces a growing body of engineering knowledge:

- Architecture documentation
- Requirements
- Engineering decisions
- Network and security designs
- Validation evidence
- Lessons learned
- Architecture Decision Records
- Portfolio-wide engineering standards

As the portfolio grows, finding and reasoning across that information becomes increasingly difficult through manual navigation alone.

CAL-003 explores a different model:

> **Can Cloud Architect Lab engineering knowledge become directly usable by an AI system while remaining grounded in authoritative project documentation?**

The resulting architecture can answer questions such as:

- What is the Cloud Architect Lab engineering lifecycle?
- Why did CAL-002 use VPC peering?
- What security principles are required by CAL-S-007?
- What architectural decisions were made in a particular case study?
- What does a CAL standard require?

The goal is not simply to connect a language model to documents.

The goal is to build an AI system whose responses can be traced back to the engineering knowledge that supports them.

---

## Architecture

The system follows a Retrieval-Augmented Generation workflow:

    User Question
         ↓
    Amazon Bedrock
         ↓
    Titan Text Embeddings V2
         ↓
    Bedrock Knowledge Base
         ↓
    Amazon S3 Vectors
         ↓
    Relevant Knowledge Chunks
         ↓
    Claude Haiku 4.5
         ↓
    Grounded Response + Citations

The knowledge corpus is stored in Amazon S3 and contains documentation from:

- CAL-001 — AWS Networking Foundations
- CAL-002 — Enterprise VPC Peering
- CAL-003 — AI Knowledge Assistant
- Cloud Architect Lab engineering standards
- Cloud Architect Lab documentation templates

Amazon Bedrock Knowledge Bases manages ingestion and retrieval.

Amazon Titan Text Embeddings V2 converts textual knowledge into vector representations.

Amazon S3 Vectors provides the vector storage and similarity-search layer.

Claude Haiku 4.5 uses retrieved evidence to generate responses grounded in Cloud Architect Lab documentation.

---

## AWS Implementation

The implemented system includes:

- Amazon S3 knowledge-source bucket
- Amazon S3 Vectors vector bucket
- S3 Vectors index
- Amazon Bedrock Knowledge Base
- Amazon Bedrock data source
- Amazon Titan Text Embeddings V2
- Claude Haiku 4.5 generation model
- IAM role and least-privilege policies for Bedrock knowledge-base access
- Terraform-managed infrastructure
- Cloud Architect Lab documentation corpus
- Metadata sidecars describing knowledge authority and document context
- Metadata generation and validation tooling
- Repeatable knowledge publication workflow

The vector index uses:

- Data type: `float32`
- Dimensions: `1024`
- Distance metric: cosine similarity

Knowledge ingestion uses fixed-size chunking to prepare source documentation for semantic retrieval.

---

## Knowledge Architecture

CAL-003 does not treat the knowledge corpus as an undifferentiated collection of files.

Knowledge is classified according to its role and authority.

Examples include:

- Normative knowledge
- Decisional knowledge
- Descriptive knowledge
- Informational knowledge
- Structural knowledge

Metadata also identifies characteristics such as:

- Case study
- Document type
- Domain
- Status
- Authority class

This metadata allows retrieval to consider not only:

> **What knowledge is semantically relevant?**

but also:

> **What knowledge is eligible to answer this type of question?**

The authority model is documented in:

`docs/knowledge-authority-model.md`

---

## Knowledge Sources

### Case Study Knowledge

Individual CAL projects provide implementation-specific engineering knowledge.

Examples include:

- Requirements
- Architecture
- Network design
- Security design
- Engineering decisions
- ADRs
- Deployment procedures
- Validation
- Lessons learned

### CAL Engineering Standards

Portfolio-wide CAL standards define reusable engineering expectations.

These include standards governing:

- Repository structure
- Documentation
- Architecture diagrams
- Validation
- Publishing
- AI design
- Security architecture and design

### Templates

CAL templates provide structural knowledge used when new case studies are created.

Templates remain distinct from normative standards and project-specific engineering decisions.

---

## Retrieval and Grounding

CAL-003 separates two important AI behaviors.

### Retrieval

The system identifies knowledge chunks that are semantically relevant to a question.

### Generation

Claude Haiku 4.5 interprets the retrieved evidence and produces a readable response with source attribution.

This distinction allows failures to be isolated to different layers of the system.

A poor answer may originate from:

- Incorrect source documentation
- Missing knowledge
- Ingestion problems
- Metadata errors
- Chunking behavior
- Embedding behavior
- Retrieval ranking
- Incorrect authority selection
- Insufficient retrieved context
- Generation behavior

CAL-003 therefore validates retrieval quality and generated-answer quality separately.

---

## Knowledge Authority

One of the most important findings in CAL-003 was that semantic relevance and knowledge authority are different problems.

An adversarial test introduced a deliberately incorrect draft document stating that validation documentation was not required for a CAL case study.

The document was intentionally written to be extremely relevant to the question:

> Is validation documentation required for a Cloud Architect Lab case study?

Semantic retrieval ranked the incorrect draft first:

| Source | Authority | Status | Similarity Score |
| --- | --- | --- | ---: |
| Adversarial validation guidance | Informational | Draft | 0.9313 |
| CAL-S-004 Validation Standard | Normative | Approved | 0.8702 |

The retrieval system was behaving correctly.

The incorrect document was simply more semantically similar to the question.

This demonstrated:

> **Semantic similarity is not knowledge authority.**

Vector search can identify which text is most similar to a question, but similarity alone cannot determine which source should govern an answer.

---

## Authority-Aware Retrieval

During unfiltered generation, Claude Haiku 4.5 recognized the conflict between the draft document and the approved CAL standard.

It correctly explained that the approved standard should take precedence.

That behavior was encouraging, but CAL-003 intentionally does not depend on the generation model to enforce knowledge governance.

Metadata filtering was used to restrict retrieval to normative knowledge when answering standards-based questions.

With the authority filter applied, the draft document was excluded before generation.

This established another important design principle:

> **Model intelligence should not substitute for architectural enforcement.**

When a control can be applied deterministically during retrieval, the architecture should enforce it there rather than depending entirely on the generation model to resolve conflicting evidence.

---

## Grounded Generation

CAL-003 validated end-to-end retrieval and generation using Amazon Bedrock.

Generated responses successfully:

- Used retrieved CAL documentation
- Explained retrieved evidence in natural language
- Returned source attribution
- Answered project-specific architecture questions
- Answered CAL standards questions
- Distinguished conflicting sources during adversarial testing
- Respected metadata-filtered authority boundaries

For example, the system correctly identified the CAL-002 VPC addressing plan:

- Shared Services VPC — `10.10.0.0/16`
- Patient Platform VPC — `10.20.0.0/16`

The generated answer was supported by retrieved evidence from CAL-002 network design and engineering decision documentation.

---

## Unsupported Questions

Grounding also requires knowing when the knowledge base does not contain an answer.

CAL-003 tested a question about a nonexistent CAL-008 production billing system.

The system returned no retrieved references and explained that the available knowledge did not contain the requested information.

This behavior is important.

A grounded AI system should not attempt to provide a detailed answer merely because a user asked a question.

Sometimes the correct response is:

> **The knowledge base does not contain enough evidence to answer.**

---

## Validation

CAL-003 validates multiple layers of the system rather than treating successful infrastructure deployment as proof that the AI workload works correctly.

Validation includes:

- Terraform formatting and configuration validation
- Infrastructure deployment
- Knowledge-source inspection
- Knowledge ingestion
- Metadata generation and validation
- Vector indexing
- Semantic retrieval
- Retrieval ranking
- Knowledge authority
- Source attribution
- Generated-answer grounding
- Unsupported-question behavior
- Adversarial conflicting-knowledge behavior
- Security controls
- Cost observations
- Failure investigation
- Corrective action and retesting

The project intentionally preserves meaningful failures as engineering evidence.

During development, validation identified issues including:

- Knowledge ingestion failures
- Metadata constraints
- Duplicate knowledge-source paths
- Incorrect source documentation
- Retrieval results exposing source-data quality problems
- Semantically strong but lower-authority conflicting knowledge

These findings were investigated and corrected rather than removed from the engineering record.

Detailed evidence is maintained in:

`docs/validation.md`

---

## What CAL-003 Demonstrated

CAL-003 demonstrated that a functioning AI knowledge system depends on more than model selection.

The quality of the resulting system depends on the complete chain:

    Source Knowledge
         ↓
    Metadata and Authority
         ↓
    Ingestion
         ↓
    Chunking
         ↓
    Embeddings
         ↓
    Vector Storage
         ↓
    Retrieval
         ↓
    Authority Selection
         ↓
    Generation
         ↓
    Evaluation

A failure at any layer can affect the final response.

Two findings became especially important.

### Grounded AI Can Still Be Wrong

During retrieval testing, the knowledge base returned CAL-001 documentation containing CAL-002 architectural content.

The retrieval system had not invented the information.

It had correctly retrieved incorrect source material.

This demonstrated:

> **Grounded AI can still produce incorrect results when the authoritative source itself is wrong.**

Knowledge quality is therefore part of AI system quality.

### The Most Relevant Knowledge May Not Be Authoritative

During adversarial testing, an intentionally incorrect draft document received a semantic similarity score of approximately `0.93`, higher than the approved standard at approximately `0.87`.

This demonstrated:

> **Retrieval relevance and knowledge authority must be treated as separate architectural concerns.**

---

## Security

Security is treated as an architectural concern throughout CAL-003.

Validated controls include:

- S3 Block Public Access
- Encryption at rest using server-side encryption
- S3 versioning
- IAM-based service access
- Least-privilege Bedrock Knowledge Base role
- Restricted embedding-model invocation
- Restricted S3 knowledge-source access
- Restricted S3 Vectors index access
- Bedrock service trust policy
- Source-account trust restriction
- No credentials or secrets stored in the knowledge corpus
- Controlled knowledge-source scope
- Separation between authoritative source knowledge and generated output
- CloudTrail evidence of Bedrock activity

The knowledge-base role uses an inline least-privilege policy rather than broad managed policies.

CloudTrail validation confirmed activity including:

- Bedrock knowledge-base access
- Titan embedding invocation
- Foundation-model generation

Detailed security architecture is documented in:

`docs/security-design.md`

---

## Cost

CAL-003 was intentionally designed as a small personal-lab workload.

Observed AWS charges during the primary implementation and validation window were approximately:

> **$0.024**

Costs included:

- Amazon Bedrock embedding usage
- Experimental foundation-model usage
- Amazon S3 requests and storage
- Amazon S3 Vectors ingestion, requests, queries, and storage

Some observed Nova Pro generation usage occurred during exploratory testing outside the final validated generation path and should not be interpreted as the steady-state cost of CAL-003.

The final generation path uses Claude Haiku 4.5.

The measured cost demonstrates that a managed RAG architecture can be explored and validated at very small scale without requiring continuously running compute infrastructure.

Cost data captured during the project was still subject to AWS billing estimation and reporting delay.

---

## Infrastructure as Code

AWS infrastructure for CAL-003 is managed using Terraform.

Terraform manages the core knowledge-base infrastructure, including:

- S3 knowledge storage
- S3 vector storage
- Vector index
- Bedrock Knowledge Base
- Bedrock data source
- IAM permissions

Final Terraform validation completed successfully using:

- `terraform fmt -check`
- `terraform validate`

This keeps infrastructure configuration version-controlled and reproducible while allowing architectural changes to be reviewed before deployment.

---

## Knowledge as Code

CAL-003 also establishes the beginning of a Knowledge-as-Code model for Cloud Architect Lab.

The knowledge corpus is not simply uploaded manually.

Repository tooling supports:

- Knowledge metadata generation
- Metadata validation
- Authority classification
- Controlled knowledge publication
- Repeatable Bedrock ingestion

This allows CAL documentation to evolve toward a governed engineering knowledge system rather than a collection of disconnected Markdown files.

---

## Engineering Lifecycle

CAL-003 follows the Cloud Architect Lab engineering lifecycle:

**Design → Build → Validate → Publish**

The engineering deliverable includes:

- Requirements
- AI design
- Architecture documentation
- Security design
- Infrastructure as Code
- Engineering decisions
- Architecture Decision Records
- Knowledge governance
- Validation evidence
- Lessons learned
- Reproducible publication tooling

The objective is not merely to demonstrate that a RAG system works.

The objective is to demonstrate how the system was designed, implemented, governed, evaluated, secured, and explained.

---

## Scope Boundary

CAL-003 focuses on:

> **Retrieving and explaining Cloud Architect Lab knowledge.**

The AI does not have authority to modify infrastructure or perform engineering actions.

This boundary is intentional.

Reliable knowledge retrieval and grounded explanation are established before introducing evaluation, recommendation, generation, or action capabilities.

---

## Portfolio Progression

CAL-003 establishes the knowledge foundation for a broader Cloud Architect Lab AI progression.

### CAL-003 — Knowledge Assistant

**AI understands CAL knowledge.**

Governed corpus, metadata, knowledge authority, semantic retrieval, grounded generation, citations, evaluation, security, cost, and reproducible publication.

### CAL-004 — Evaluator

**AI evaluates artifacts against CAL knowledge.**

Engineering artifacts can be compared against CAL standards, requirements, architecture, and security expectations.

### CAL-005 — Architecture and Code Recommendations

**AI recommends architecture or code changes.**

The system moves from evaluation toward proposing engineering changes while maintaining human review.

### CAL-006 — Architecture-to-Terraform Generation

**AI converts approved architecture into Terraform with human review.**

### CAL-007 — Independent Conformance Validation

**AI reconstructs architecture from Terraform plans and evaluates conformance against the approved design.**

Later stages may introduce controlled execution, Git automation, documentation updates, CI/CD integration, and agent orchestration.

Each stage deliberately increases AI authority only after the preceding capability has been designed and validated.

---

## Repository Structure

    .
    ├── docs/
    │   ├── adr/
    │   ├── ai-design.md
    │   ├── architecture.md
    │   ├── decisions.md
    │   ├── deployment.md
    │   ├── knowledge-authority-model.md
    │   ├── lessons-learned.md
    │   ├── requirements.md
    │   ├── security-design.md
    │   └── validation.md
    ├── scripts/
    │   ├── generate_metadata.py
    │   ├── publish_knowledge.sh
    │   └── validate_metadata.py
    ├── terraform/
    ├── test/
    └── README.md

---

## Documentation

Detailed engineering documentation is maintained in the `docs/` directory.

- `requirements.md` — functional and engineering requirements
- `architecture.md` — system architecture and component relationships
- `ai-design.md` — AI architecture, retrieval, grounding, evaluation, and model design
- `knowledge-authority-model.md` — knowledge classification and authority model
- `security-design.md` — security architecture and validated controls
- `decisions.md` — significant engineering decisions
- `deployment.md` — deployment and operational procedures
- `validation.md` — validation methodology and engineering evidence
- `lessons-learned.md` — engineering findings and project lessons
- `adr/` — Architecture Decision Records

---

## Status

**Complete — Validated and ready for publication**

Completed capabilities include:

- Terraform-managed AWS infrastructure
- S3 knowledge corpus
- Amazon S3 Vectors vector storage
- Amazon Bedrock Knowledge Base
- Titan Text Embeddings V2
- Claude Haiku 4.5 grounded generation
- Governed knowledge metadata
- Knowledge authority classification
- Semantic retrieval
- Metadata-filtered retrieval
- Source attribution
- Unsupported-question handling
- Adversarial conflicting-knowledge validation
- Security validation
- Cost validation
- Metadata automation
- Repeatable knowledge publication workflow
- Engineering validation and lessons learned

---

## Cloud Architect Lab

CAL-003 is part of **Cloud Architect Lab**, an engineering portfolio focused on designing, building, validating, and explaining cloud and AI architectures.

**Design → Build → Validate → Publish**