# ADR-001 — Use Amazon S3 Vectors for CAL-003 Vector Storage

## Status

Accepted

## Context

CAL-003 requires vector storage and semantic retrieval for an Amazon Bedrock Knowledge Base implementing Retrieval-Augmented Generation over Cloud Architect Lab documentation.

Several AWS-based architectures could satisfy the vector-storage requirement, including more feature-rich vector database and search platforms.

CAL-003 is a personal learning and portfolio workload with a deliberately constrained operating budget. The expected knowledge corpus is small, query volume is low, and the workload does not require the throughput, scaling characteristics, query capabilities, or operational features of a larger dedicated vector database platform.

The architecture also prioritizes managed AWS services so that CAL-003 can focus on Retrieval-Augmented Generation behavior, grounding, metadata, authority-aware retrieval, security, evaluation, and model integration rather than operating a vector database.

## Decision

CAL-003 will use Amazon S3 Vectors as the vector storage layer for the Amazon Bedrock Knowledge Base.

The vector index uses:

    data type:       float32
    dimensions:      1024
    distance metric: cosine

The implementation uses Amazon Titan Text Embeddings V2 to generate embeddings compatible with the configured vector index.

## Decision Drivers

The decision was based on the following factors:

### Cost

CAL-003 is a personally funded lab environment.

Persistent infrastructure with meaningful idle cost is undesirable for a workload that may remain inactive for extended periods.

S3 Vectors provides a cost model better aligned with the small corpus and intermittent usage expected by CAL-003.

### Operational Simplicity

CAL-003 does not require operation of a dedicated vector database cluster or search domain.

Reducing infrastructure and operational overhead allows the case study to focus on AI architecture and retrieval behavior rather than database administration.

### Workload Scale

The initial CAL knowledge corpus is small and retrieval volume is expected to remain low.

CAL-003 does not currently require the throughput or scaling capabilities that could justify a more complex vector database architecture.

### Bedrock Knowledge Base Integration

S3 Vectors integrates with Amazon Bedrock Knowledge Bases and supports the managed RAG architecture selected for CAL-003.

This preserves the project's goal of learning managed retrieval architecture before implementing individual RAG components independently.

### Metadata Filtering

S3 Vectors supports metadata filtering alongside semantic vector retrieval.

CAL-003 requires this capability to experiment with document classification and context-aware knowledge authority policies.

Authority metadata can therefore constrain the eligible retrieval domain while semantic similarity ranks relevant knowledge within that domain.

### Retrieval Requirements

CAL-003 currently requires semantic vector retrieval.

The selected S3 Vectors architecture does not provide hybrid lexical/vector search through the current Bedrock Knowledge Base integration.

Hybrid search could provide advantages for workloads requiring strong keyword, identifier, or exact-term matching.

CAL-003 does not currently require those capabilities strongly enough to justify selecting a more complex retrieval platform.

This limitation is accepted for the current workload and should be reconsidered if future CAL requirements depend on hybrid retrieval.

## Alternatives Considered

### Amazon OpenSearch Serverless

Amazon OpenSearch Serverless was considered as the vector retrieval platform for CAL-003.

OpenSearch Serverless provides capabilities beyond the current requirements of CAL-003, including more advanced search behavior and support for hybrid lexical and vector retrieval when used with an appropriately configured Amazon Bedrock Knowledge Base.

This could be valuable for future CAL workloads where queries depend heavily on exact terminology, resource identifiers, error messages, configuration values, or other cases where lexical matching complements semantic similarity.

OpenSearch Serverless was not selected for the initial CAL-003 implementation because:

- CAL-003 has a small knowledge corpus.
- Expected query volume is low.
- The project does not currently require hybrid search.
- The additional search capabilities are not required to validate the initial RAG and knowledge-authority architecture.
- The additional infrastructure and cost were not justified for the current personal-lab workload.
- S3 Vectors provides the metadata filtering required for the CAL authority experiments without introducing a more capable search platform than the workload currently requires.

**Decision:** Rejected for the initial CAL-003 implementation because its additional capabilities and operational footprint exceed current workload requirements.

**Reconsider if:** CAL requires hybrid lexical/vector retrieval, advanced search behavior, higher query throughput, or retrieval capabilities not provided by S3 Vectors.

---

### Amazon Aurora PostgreSQL-Compatible Edition with pgvector

Amazon Aurora PostgreSQL-Compatible Edition with vector capabilities was considered as another possible vector storage architecture.

Aurora would provide a relational database platform alongside vector retrieval and could be appropriate for workloads where vector data must be integrated with structured application data, relational queries, transactional workloads, or database-centric application architecture.

CAL-003 does not currently require a relational database.

Introducing Aurora primarily to provide vector storage would add database infrastructure and operational considerations that are unnecessary for the current knowledge-assistant workload.

Aurora was not selected because:

- CAL-003 does not require relational application data.
- The current workload does not require SQL access to vector-associated data.
- Operating a database layer would increase architectural complexity.
- The additional capabilities would not materially improve the current authority-aware retrieval experiments.
- S3 Vectors more closely matches the project's small, low-query-volume, managed-storage requirements.

**Decision:** Rejected because CAL-003 does not currently have a relational-data requirement sufficient to justify introducing a database platform for vector retrieval.

**Reconsider if:** Future CAL workloads combine structured relational data with semantic retrieval, require SQL-based data access, or introduce application requirements that already justify an Aurora database.

---

### External Managed Vector Databases

External managed vector database platforms were also considered conceptually.

Dedicated vector database services may provide advanced vector-search capabilities, high retrieval performance, specialized indexing, operational tooling, and features designed specifically for large or demanding AI retrieval workloads.

CAL-003 intentionally prioritizes an AWS-managed architecture and currently has no requirement that justifies introducing an additional external platform.

An external vector database was not selected because:

- CAL-003 is intentionally centered on AWS architecture.
- The knowledge corpus is small.
- Query volume is low.
- Current retrieval requirements are satisfied by AWS-native services.
- Introducing another platform would add an additional service boundary, security model, operational dependency, and cost model.
- The additional capabilities would provide limited benefit to the current case study.

**Decision:** Rejected for the initial implementation because the current workload does not require the additional capabilities or external dependency.

**Reconsider if:** Future requirements demonstrate that an external vector platform provides a material capability, performance, operational, or cost advantage that cannot be reasonably satisfied by the selected AWS architecture.

---

## Alternative Selection Summary

The alternatives were not rejected because they are inferior vector-storage technologies.

They were rejected because they did not provide a better fit for the requirements of CAL-003.

The selection favored the architecture that satisfied the current requirements with the least unnecessary infrastructure:

| Option | Strength | CAL-003 Assessment |
|---|---|---|
| S3 Vectors | Managed, cost-conscious semantic vector retrieval with metadata filtering | **Selected** |
| OpenSearch Serverless | Advanced search, hybrid retrieval, higher-query search workloads | More capability than currently required |
| Aurora PostgreSQL + pgvector | Vector retrieval integrated with relational data and SQL | No current relational-data requirement |
| External vector database | Specialized vector-search capabilities and tooling | Additional platform not currently justified |

The decision reflects a workload-fit principle:

> **Select the least complex architecture that fully satisfies the current requirements while preserving a clear path to a more capable platform when requirements justify it.**

## Consequences

### Positive

- Lower operational complexity
- Cost profile appropriate for a personal lab
- Managed integration with Amazon Bedrock Knowledge Bases
- Metadata filtering supports CAL authority experiments
- Reduced infrastructure footprint
- Architecture remains focused on AI and RAG behavior

### Negative

- No hybrid lexical/vector search in the selected architecture
- Fewer advanced retrieval capabilities than more feature-rich vector platforms
- May not be appropriate for substantially larger or higher-throughput workloads
- Future CAL requirements may require migration to another vector storage or search architecture

## Reconsideration Triggers

This decision should be revisited if CAL requires:

- hybrid lexical/vector retrieval
- substantially higher query throughput
- substantially larger vector collections
- advanced search or ranking capabilities
- retrieval features not supported by S3 Vectors
- performance characteristics that S3 Vectors cannot satisfy
- a different cost/performance tradeoff at increased workload scale

## Relationship to the Knowledge Authority Model

This ADR represents `decisional` knowledge.

It documents an approved architectural choice and the reasoning behind that choice.

Questions such as:

> Why did CAL-003 choose S3 Vectors?

should therefore prefer decisional authority rather than relying only on descriptive architecture documentation or reflective lessons learned.
