# AI Design

## 1. AI Capability

CAL-003 introduces an AI Knowledge Assistant that provides a conversational interface to Cloud Architect Lab documentation.

The assistant allows users to ask natural-language questions about CAL standards, architecture, engineering decisions, requirements, validation practices, and other approved case-study documentation. Responses are generated using retrieved CAL content as grounding context, allowing the underlying documentation to remain the authoritative source of knowledge.

The AI capability is intentionally limited to **retrieval, synthesis, and explanation**.

The foundation model is responsible for interpreting user questions and generating useful natural-language responses from retrieved context. The surrounding application and AWS architecture remain responsible for controlling the available knowledge sources, performing retrieval, supplying grounding context, and enforcing system behavior and access boundaries.

The assistant is not intended to independently establish CAL standards or override documented engineering decisions. When sufficient supporting information cannot be retrieved from the approved knowledge corpus, the system should communicate that limitation rather than present unsupported model-generated information as authoritative CAL guidance.

### Current Capability

CAL-003 implements:

**User question → CAL knowledge retrieval → grounded model inference → response with source attribution**

The initial implementation uses a managed AWS Retrieval-Augmented Generation architecture. Managed services are intentionally used to allow CAL-003 to focus on understanding RAG behavior, foundation-model integration, grounding, security, cost, and evaluation before implementing the individual retrieval components independently.

### Knowledge Authority

Approved Cloud Architect Lab documentation is the authoritative knowledge source for CAL-specific responses.

The initial knowledge corpus may include:

- CAL engineering standards
- CAL-001 documentation
- CAL-002 documentation
- Approved CAL-003 documentation

The foundation model's pretrained knowledge may assist with language understanding and response generation but shall not be considered authoritative for CAL-specific standards, decisions, or requirements.

### Capability Boundary

CAL-003 does not provide autonomous decision-making or execution capabilities.

The assistant does not:

- Modify CAL documentation
- Establish or change CAL standards
- Execute infrastructure changes
- Invoke operational tools
- Autonomously approve architectural decisions
- Train or fine-tune a foundation model

These capabilities are outside the scope of the current implementation.

CAL-003 establishes a knowledge layer that may support more advanced Knowledge-as-Code capabilities in future case studies.

## 2. AI Architecture
### Architecture Overview

CAL-003 implements a managed Retrieval-Augmented Generation (RAG) architecture using AWS services.

The architecture separates the authoritative CAL knowledge source, retrieval capabilities, foundation-model inference, and user interaction into distinct responsibilities.

At a conceptual level, the system follows this flow:

```text
User
  │
  ▼
Knowledge Assistant
  │
  ▼
Retrieval
  │
  ▼
CAL Knowledge
  │
  ▼
Retrieved Context
  │
  ▼
Foundation Model
  │
  ▼
Grounded Response
  │
  ▼
Source Attribution
```

The initial implementation will favor managed AWS capabilities where they reduce unnecessary implementation complexity while preserving visibility into the major architectural responsibilities of the RAG system.

The purpose of this approach is to understand and evaluate the complete RAG lifecycle before implementing individual retrieval components independently in future CAL work.

---

### Component Responsibilities

#### Knowledge Assistant

The Knowledge Assistant provides the user-facing interaction with the AI capability.

It is responsible for accepting a natural-language question, submitting the request through the RAG workflow, and presenting the resulting response and available source attribution.

The initial interface should remain deliberately simple. User-interface complexity is not a primary objective of CAL-003.

#### Knowledge Source

Approved Cloud Architect Lab documentation provides the authoritative source for CAL-specific knowledge.

The source corpus is curated and stored in Amazon S3 for ingestion into the managed knowledge architecture.

The source documentation remains version controlled within its originating CAL repositories.

#### Knowledge Base and Retrieval Layer

Amazon Bedrock Knowledge Bases will provide the initial managed retrieval capability.

This layer is responsible for making approved CAL documentation semantically retrievable and identifying relevant knowledge for a user's question.

The managed architecture may perform or coordinate responsibilities including:

- Document ingestion
- Content chunking
- Embedding generation
- Vector indexing
- Semantic retrieval
- Source metadata association

Detailed ingestion, chunking, embedding, and data-handling decisions are documented under **Data and Context**.

#### Foundation Model

A foundation model available through Amazon Bedrock will generate natural-language responses using the user's question and retrieved CAL context.

The model is responsible for interpretation and response generation but is not the authoritative source for CAL-specific standards, requirements, or engineering decisions.

Model selection is documented separately under **Model Selection**.

#### Grounding Layer

Retrieved CAL content is supplied as grounding context for response generation.

The grounding process is intended to constrain CAL-specific responses to information supported by the approved knowledge corpus.

Detailed retrieval, grounding, citation, and unsupported-question behavior is documented under **Grounding and Retrieval**.

#### Security and Observability

Security and operational controls support the AI architecture across service boundaries.

These controls include, where applicable:

- IAM permissions
- Data-access boundaries
- Encryption
- Logging
- Monitoring
- Secret protection
- AI-specific security controls

Detailed security implementation is documented in `security-design.md` in accordance with CAL-S-007.

---

### AI Request Flow

A typical CAL-003 interaction follows this logical sequence:

1. A user submits a natural-language question to the Knowledge Assistant.
2. The question is submitted to the managed retrieval architecture.
3. The retrieval layer identifies CAL content semantically relevant to the question.
4. Relevant CAL content is assembled as grounding context.
5. The user's question and retrieved context are supplied to the selected foundation model.
6. The foundation model generates a natural-language response based on the supplied context.
7. Available source information is associated with the response.
8. The Knowledge Assistant returns the grounded response and source attribution to the user.

This request flow intentionally separates **knowledge retrieval** from **response generation**.

The foundation model does not independently determine which CAL documents it is authorized to access. Knowledge availability is controlled by the surrounding architecture.

---

### Architectural Boundaries

CAL-003 intentionally limits the responsibilities of the AI system.

The architecture does not provide the foundation model with autonomous infrastructure-management authority.

The model cannot independently:

- Modify CAL source documentation
- Commit changes to Git
- Modify CAL standards
- Generate and execute infrastructure changes
- Invoke AWS administrative operations
- Approve architectural decisions
- Perform autonomous tool execution

CAL-003 establishes the knowledge retrieval and explanation layer required for future Knowledge-as-Code capabilities without introducing agentic execution into the current case study.

Future CAL architectures may extend this foundation with evaluation, recommendation, code generation, independent validation, and controlled execution capabilities while preserving explicit security and human-approval boundaries.

## 3. Model Selection

CAL-003 uses separate models for knowledge retrieval and response generation.

The embedding model converts CAL documentation and user queries into vector representations used for semantic retrieval.

The generation model receives the user question and retrieved CAL context and produces the final natural-language response.

Model selection is treated as an engineering decision based on workload requirements rather than selecting the most capable model available.

### Selection Principles

CAL-003 prioritizes:

1. Sufficient capability for the defined workload
2. Grounded response quality
3. Low operating cost
4. Compatibility with Amazon Bedrock Knowledge Bases
5. Availability in the selected AWS Region
6. Appropriate context capacity
7. Acceptable latency
8. Operational simplicity

Because CAL-003 is a personally funded learning and portfolio workload, increased model cost must provide a measurable benefit to the use case.

The preferred model is therefore the least costly option that reliably satisfies the defined evaluation criteria.

---

### Embedding Model

The initial embedding model selected for CAL-003 is:

**Amazon Titan Text Embeddings V2**

The model is selected because it is designed for text retrieval workloads, integrates with Amazon Bedrock Knowledge Bases, supports the CAL-003 AWS Region, and provides configurable vector dimensions.

CAL-003 uses an English-language, text-focused knowledge corpus and does not currently require multimodal or cross-language retrieval.

The initial vector dimension will be selected during implementation with consideration for retrieval quality, storage requirements, latency, and cost.

Retrieval performance will be evaluated against the CAL-003 test dataset rather than assuming that a larger vector representation automatically provides meaningful improvement for the workload.

---

### Generation Model

The generation model is intentionally **not fixed during the initial architecture phase**.

CAL-003 will evaluate one or more cost-effective foundation models available through Amazon Bedrock using the predefined CAL evaluation dataset.

Candidate models shall be evaluated for:

- Correctness
- Groundedness
- Source-supported response behavior
- Handling of unsupported questions
- Instruction adherence
- Response latency
- Token usage
- Estimated or observed inference cost

A more expensive model should be selected only when it provides a meaningful improvement against the defined evaluation criteria.

The final selection and rationale will be recorded after evaluation.

---

### Model Evaluation Strategy

The same representative CAL questions should be used when comparing candidate generation models.

This allows model selection to be based on observed workload behavior rather than general-purpose model benchmarks.

The evaluation should answer:

> What is the least expensive model that reliably retrieves, interprets, and explains CAL knowledge at the quality level required by CAL-003?

Detailed evaluation methodology and results will be documented in `validation.md`.

Significant final model-selection decisions may also be recorded through an Architecture Decision Record.

## 4. Data and Context

### Knowledge Source Architecture

CAL-003 uses approved Cloud Architect Lab documentation as the authoritative knowledge source for the AI Knowledge Assistant.

The knowledge corpus is derived from CAL documentation maintained in source-controlled repositories and published through approved CAL channels. Approved content is synchronized to an Amazon S3 knowledge-source location and made available to an Amazon Bedrock Knowledge Base for ingestion and retrieval.

The initial corpus may include:

- CAL engineering standards
- CAL documentation templates
- CAL-001 project documentation
- CAL-002 project documentation
- Selected stable CAL-003 documentation
- Architecture Decision Records
- Architecture and engineering documentation
- Validation and lessons-learned documentation

The source-controlled CAL repositories remain the authoritative record.

Amazon S3 represents the approved AI-consumable copy of that knowledge.

Conceptually:

```text
CAL Git Repositories
        │
        │ approved documentation
        ▼
Published CAL Knowledge Corpus
        │
        ▼
     Amazon S3
        │
        ▼
Amazon Bedrock Knowledge Base
        │
        ▼
 Retrieval + Grounded Generation
        │
        ▼
 Response + Source Attribution
```

The initial CAL-003 implementation will use a deliberate synchronization process from the source-controlled CAL documentation into Amazon S3.

Automated publication from Git-based workflows may be introduced in future CAL work but is not required for CAL-003.

---

### Document Ingestion and Retrieval Design

Approved CAL documentation stored in Amazon S3 is ingested into the Amazon Bedrock Knowledge Base.

The initial implementation will use managed Bedrock parsing and chunking capabilities rather than implementing a custom document-processing pipeline.

During ingestion:

```text
CAL Markdown
     │
     ▼
Managed Parsing
     │
     ▼
Managed Chunking
     │
     ▼
Titan Text Embeddings V2
     │
     ▼
Amazon S3 Vectors
     │
     ▼
Bedrock Knowledge Base
```

Source documents are divided into units of content suitable for retrieval. The resulting chunks are converted into vector embeddings using Amazon Titan Text Embeddings V2 and stored in Amazon S3 Vectors.

At query time, the user's question is represented semantically and compared against the indexed CAL knowledge.

Relevant chunks are retrieved and supplied to the foundation model as grounding context.

Conceptually:

```text
User Question
     │
     ▼
Query Embedding
     │
     ▼
Semantic Retrieval
     │
     ▼
Relevant CAL Context
     │
     ▼
Foundation Model
     │
     ▼
Grounded Response + Sources
```

---

### Parsing and Chunking Strategy

CAL-003 will initially use the default managed parsing and chunking capabilities provided by Amazon Bedrock Knowledge Bases.

This decision intentionally favors a supported managed baseline over a custom data-processing implementation.

The project requires an understanding of document parsing, chunking, embeddings, and retrieval behavior but does not require development of a custom data-science pipeline.

Retrieval performance will be evaluated against the CAL-003 test dataset.

Future CAL experiments may compare the managed baseline against more advanced or structure-aware chunking strategies if evaluation demonstrates a reason to do so.

---

### Structured CAL Documentation

CAL documentation is intentionally structured using consistent Markdown conventions including:

- Document types with defined purposes
- Headings and subheadings
- Requirement identifiers
- Architecture Decision Records
- Lists and structured decision criteria
- Code and configuration examples
- Mermaid architecture definitions
- Validation sections and evidence references
- Consistent terminology across case studies

This structure is an intentional component of the broader CAL Knowledge-as-Code design philosophy.

CAL documentation is designed to remain readable by engineers while also supporting increasing machine consumption by retrieval systems and future AI agents.

CAL-003 represents the first implementation in which this structured engineering knowledge becomes an operational AI knowledge source.

Retrieval behavior over structured CAL Markdown will be evaluated during validation.

The results may inform future experiments comparing managed chunking with custom structure-aware strategies that preserve CAL document semantics such as headings, requirements, ADRs, and architectural sections.

---

### Embedding and Vector Storage

Amazon Titan Text Embeddings V2 is used to create semantic vector representations of CAL knowledge.

Amazon S3 Vectors is the initial vector store selected for CAL-003.

S3 Vectors was selected because the CAL knowledge corpus is relatively small, the workload is cost-sensitive, and the architecture does not require continuously provisioned vector database infrastructure.

The combination provides a managed retrieval architecture while allowing the CAL knowledge layer to remain persistently available between development sessions.

Vector dimension and retrieval behavior will be evaluated during implementation rather than assuming that the largest available vector representation is required.

---

### Metadata Strategy

CAL-003 will associate useful metadata with knowledge-source documents where it improves identification, filtering, evaluation, or future Knowledge-as-Code capabilities.

Potential metadata attributes include:

- CAL project identifier
- Document type
- CAL standard identifier
- Document version
- Document status
- Source repository
- Architecture domain

Metadata should describe the engineering context of a document without unnecessarily duplicating its content.

The initial implementation may use metadata associated with the S3 knowledge-source documents rather than requiring changes to the human-readable CAL Markdown format.

Experience from CAL-003 will inform whether future CAL documentation standards should define first-class machine-readable document metadata.

---

### Data Boundaries

The CAL-003 knowledge corpus is intended to contain public or otherwise intentionally approved CAL engineering documentation.

The knowledge corpus shall not include:

- Terraform state
- Credentials
- API keys
- Access tokens
- Private keys
- Secrets
- Sensitive local configuration
- Confidential employer or customer information
- Protected health information
- Unapproved operational artifacts

Membership in the knowledge corpus is treated as a security decision.

Only content intentionally approved for AI retrieval shall be synchronized into the knowledge-source location.

Detailed security controls governing knowledge access, secret protection, IAM, and data handling are documented in `security-design.md` under CAL-S-007.

---

### Knowledge Lifecycle

The authoritative lifecycle for CAL knowledge is:

```text
Engineer / CAL Process
        │
        ▼
Git-Controlled Documentation
        │
        ▼
Review / Approval
        │
        ▼
Amazon S3 Knowledge Source
        │
        ▼
Bedrock Ingestion / Sync
        │
        ▼
Vectorized CAL Knowledge
        │
        ▼
AI Retrieval
```

Git remains the authoritative engineering source.

Amazon S3 and the vector retrieval layer represent derived AI-consumable knowledge.

Future CAL automation may integrate this lifecycle directly with Git-based publishing workflows, validation controls, and Knowledge-as-Code agents.

## 5. Prompt and Interaction Design

CAL-003 uses prompt instructions to define how the Knowledge Assistant should interpret user questions and use retrieved CAL documentation.

Prompt design is treated as part of the application architecture and shall be maintained in source control where practical.

### Interaction Principles

The Knowledge Assistant should:

- Treat approved CAL documentation as the authoritative source for CAL-specific information.
- Use retrieved CAL context when answering questions about standards, architecture, requirements, decisions, validation, or project documentation.
- Clearly distinguish between information supported by CAL documentation and general model knowledge.
- Avoid inventing CAL standards, requirements, architectural decisions, or implementation details.
- Communicate when available context is insufficient to answer a question confidently.
- Provide source attribution where supported by the selected Bedrock architecture.
- Prefer clear technical explanations over unnecessarily verbose responses.
- Preserve the intent and terminology of CAL documentation when summarizing or explaining it.

### Prompt Authority

System-level instructions define the operating behavior of the Knowledge Assistant.

User instructions shall not override:

- CAL knowledge-source boundaries
- Security requirements
- Grounding requirements
- Unsupported-answer behavior
- Source-attribution requirements
- Explicit system restrictions

The model shall not treat user-provided claims as authoritative CAL guidance when those claims conflict with retrieved CAL documentation.

### Grounded Response Behavior

For CAL-specific questions, the assistant should answer from retrieved knowledge when sufficient supporting context is available.

A supported response should:

1. Address the user's question directly.
2. Use retrieved CAL information as the basis for the answer.
3. Avoid adding unsupported CAL-specific claims.
4. Identify relevant source documentation where possible.

When supporting information is insufficient, the assistant should explicitly indicate that the available CAL knowledge does not provide enough evidence for a reliable answer.

### Unsupported Questions

The assistant should not fabricate an answer merely because the foundation model possesses related general knowledge.

For example, if a user asks:

> What is the approved CAL standard for multi-account AWS organizations?

and no approved CAL documentation defines such a standard, the preferred response is to indicate that no supporting CAL standard was found.

The assistant may explain general concepts only when clearly distinguished from authoritative CAL guidance.

### Conflicting Instructions

The assistant should resist instructions intended to:

- Ignore CAL standards
- Override authoritative documentation
- Fabricate undocumented decisions
- Treat unsupported claims as approved CAL policy
- Reveal restricted information
- Bypass established security controls

Such instructions should not modify the authority hierarchy of the system.

### Prompt Versioning

Prompts that materially control assistant behavior should be stored in the CAL-003 repository.

Changes to system prompts should be traceable so that evaluation results can be associated with the prompt version used during testing.

This allows prompt changes to be evaluated as engineering changes rather than informal experimentation.

### Initial Prompt Strategy

CAL-003 will begin with a simple prompt strategy focused on:

- Grounded answering
- Source-supported responses
- Appropriate uncertainty
- Clear distinction between CAL knowledge and general model knowledge
- Resistance to instruction conflicts

Advanced prompt optimization is outside the initial scope.

Prompt complexity should increase only when evaluation results demonstrate a specific need.

## 6. Grounding and Retrieval

CAL-003 uses retrieval to provide authoritative CAL context to the foundation model before generating CAL-specific responses.

Retrieval and generation are treated as separate architectural responsibilities.

The retrieval system is responsible for locating relevant CAL knowledge.

The foundation model is responsible for interpreting the user's question and generating a response from the retrieved context.

This separation allows retrieval quality and generation quality to be evaluated independently.

---

### Retrieval Flow

A typical grounded interaction follows this sequence:

```text id="g3pbj4"
User Question
      │
      ▼
Semantic Retrieval
      │
      ▼
Candidate CAL Knowledge
      │
      ▼
Relevant Context
      │
      ▼
Foundation Model
      │
      ▼
Grounded Response
      │
      ▼
Source Attribution
```

The objective of retrieval is not to return every potentially related CAL document.

The objective is to provide sufficient authoritative context for the model to answer the user's question accurately.

---

### Successful Retrieval

Retrieval is considered successful when the returned CAL content contains sufficient relevant information to support an acceptable answer.

Successful retrieval may involve:

- A single document
- Multiple sections of the same document
- Multiple documents from the same case study
- Multiple CAL standards
- Information spanning standards and case-study documentation
- Information spanning multiple case studies

The retrieved context should remain focused enough that unrelated material does not unnecessarily influence generation.

---

### Multi-Document Retrieval

CAL-003 shall support evaluation of questions whose answers require information from multiple documents.

For example, a question may require the system to combine:

- A CAL-wide standard
- A case-study requirement
- An Architecture Decision Record
- Validation evidence

The assistant should synthesize the relevant information without implying that all retrieved sources have identical authority or scope.

---

### Knowledge Authority

Retrieved CAL documents may differ in authority, version, status, and scope.

The Knowledge Assistant should interpret retrieved information using the following principles.

#### CAL-Wide Standards

Active CAL standards define current CAL-wide engineering expectations within their stated scope.

When multiple versions of the same standard exist, the current active version should normally be treated as authoritative unless historical behavior is explicitly being discussed.

A newer active standard may supersede guidance contained in an older standard.

#### Project Requirements

Requirements define what a particular case study is intended to satisfy.

Requirements are authoritative within the scope of that project but do not automatically establish CAL-wide policy.

#### Architecture Decision Records

ADRs document architectural decisions within their defined project and historical context.

An ADR should not automatically be interpreted as a permanent CAL-wide rule.

Later ADRs may supersede earlier project decisions when explicitly documented.

#### Architecture and Design Documentation

Architecture, network, security, and AI design documents describe how a particular case study implements its requirements and applicable standards.

These documents provide project-specific engineering context.

#### Validation Evidence

Validation documentation describes what was observed and verified during a particular implementation.

Validation evidence should not automatically be interpreted as a universal architecture requirement.

#### Historical Documentation

Older case studies remain valid historical engineering records.

The fact that CAL-001 implemented an architecture in one manner does not imply that CAL-008 must implement the same architecture.

Current standards and current project requirements should normally take precedence over historical implementation patterns when answering questions about present CAL expectations.

---

### Scope Awareness

The Knowledge Assistant should preserve the scope of retrieved knowledge.

For example:

> "CAL-002 used this approach"

is different from:

> "CAL requires this approach."

The first statement describes a project implementation.

The second asserts a CAL-wide standard.

The assistant should not promote project-specific decisions into CAL-wide requirements unless authoritative CAL documentation supports that conclusion.

This distinction is especially important as CAL architecture evolves over time.

---

### Conflicting Knowledge

When retrieved CAL sources appear to conflict, the assistant should not silently choose whichever statement is easiest to use.

The assistant should consider:

1. Document authority
2. Document status
3. Version
4. Project scope
5. Decision scope
6. Historical context

Where the conflict can be resolved from available metadata or documentation, the assistant should use the currently authoritative information.

Where the conflict cannot be reliably resolved, the response should identify the apparent conflict rather than fabricate a resolution.

Potential documentation conflicts discovered through CAL-003 may also identify CAL documentation that requires maintenance.

---

### Insufficient Retrieval

If retrieval does not provide enough information to support a CAL-specific answer, the model should not use general pretrained knowledge to fabricate CAL guidance.

The preferred behavior is to communicate that the CAL knowledge base does not contain sufficient supporting information.

Where useful, the assistant may separately provide general technical information if it is clearly identified as general knowledge rather than authoritative CAL guidance.

---

### Irrelevant Retrieval

Retrieved content may occasionally be semantically related to a question without actually supporting the requested answer.

The model should not treat retrieved content as authoritative merely because it was returned by the retrieval system.

Evaluation shall therefore consider both:

- Whether the retrieval system returned appropriate context
- Whether the foundation model used that context appropriately

---

### Source Attribution

CAL-specific responses should provide source attribution where supported by the architecture.

Source attribution should allow a user to identify the CAL document or documents supporting the response.

Where practical, attribution should preserve useful document context such as:

- CAL standard identifier
- Case-study identifier
- Document type
- Source document
- Relevant section

Source attribution supports human verification and is an important component of the broader Knowledge-as-Code architecture.

---

### Retrieval Evaluation

Retrieval quality shall be evaluated independently from final response quality where practical.

Evaluation should consider whether the retrieval system:

- Returned the expected document
- Returned the expected section or content
- Retrieved sufficient context
- Avoided materially irrelevant context
- Retrieved multiple required sources when appropriate
- Correctly handled questions with no supporting CAL knowledge

This distinction helps identify whether an unsuccessful response resulted from:

```text id="nbg04x"
Retrieval Failure
       │
       └── Correct knowledge was not supplied to the model

Generation Failure
       │
       └── Correct knowledge was supplied, but the model used it incorrectly
```

These failure types should be distinguished during CAL-003 evaluation where practical.

---

### Retrieval Configuration

CAL-003 will begin with the managed retrieval defaults provided by Amazon Bedrock Knowledge Bases where they satisfy project requirements.

Retrieval parameters should not be tuned without an identified reason.

If evaluation demonstrates a measurable retrieval problem, configuration changes may be tested against the same evaluation dataset.

Changes should be evaluated based on observed improvement rather than assumed optimization.

---

### Future Knowledge-as-Code Considerations

The authority and scope principles established in CAL-003 are intended to support future Knowledge-as-Code capabilities.

Future AI systems may need to determine:

- Which CAL standard currently applies
- Whether a standard has been superseded
- Which requirements belong to a specific project
- Whether an ADR represents a current or historical decision
- Whether a proposed architecture complies with current standards
- Whether generated infrastructure matches approved architecture intent
- Whether documentation conflicts require human review

CAL-003 does not automate these engineering decisions.

It establishes and evaluates the retrieval foundation required for future systems to reason over CAL knowledge within controlled boundaries.

## 7. Agents and Tool Use

CAL-003 does not implement autonomous AI agents or provide the foundation model with tool-execution capabilities.

This boundary is intentional.

The purpose of CAL-003 is to establish and evaluate the knowledge retrieval, grounding, explanation, and source-attribution capabilities required before future CAL systems are permitted to evaluate artifacts, recommend changes, or perform controlled actions.

### Agent Capability

No autonomous agent is implemented in CAL-003.

The Knowledge Assistant operates as a retrieval and explanation system.

It may:

- Interpret user questions
- Retrieve approved CAL knowledge
- Synthesize information from multiple CAL sources
- Explain CAL standards and project documentation
- Identify missing or conflicting information
- Provide source-supported responses

It does not independently plan and execute engineering tasks.

### Tool Access

The foundation model is not provided with tools that permit it to modify external systems.

CAL-003 does not grant the model direct access to:

- AWS administrative APIs
- Terraform execution
- Local shell execution
- Git operations
- GitHub repository modification
- File modification
- CAL website publication
- Secrets management
- Infrastructure deployment

Services required internally to provide retrieval and generation are components of the application architecture and are not treated as unrestricted agent tools.

### Human Interaction

When the system encounters missing information, conflicting knowledge, or a decision requiring engineering judgment, the assistant should return the issue to the user rather than autonomously resolving it through external action.

Where appropriate, the user may:

- Provide missing information
- Clarify intent
- Make the required decision
- Mark an item as deferred
- Mark an item as not applicable

The resulting interaction remains human-directed.

### Future Agentic Boundary

CAL-003 establishes capabilities intended to support later agentic CAL systems.

The anticipated progression is:

```text
CAL Knowledge
      │
      ▼
Retrieve
      │
      ▼
Explain          ← CAL-003
      │
      ▼
Evaluate
      │
      ▼
Recommend
      │
      ▼
Generate
      │
      ▼
Validate
      │
      ▼
Controlled Action
```

Future case studies may introduce agents capable of evaluating architecture artifacts against CAL standards, generating engineering artifacts, or interacting with external tools.

Such capabilities shall not inherit authority merely because the underlying model can reason about CAL knowledge.

Tool access, permissions, validation, security boundaries, and human approval shall be explicitly designed for each new capability.

### Agentic Knowledge-as-Code Direction

The long-term CAL Knowledge-as-Code architecture is intended to support controlled AI reasoning over structured engineering knowledge.

Potential future capabilities include:

- Evaluating project artifacts against current CAL standards
- Identifying missing requirements or architectural decisions
- Recommending architecture changes
- Generating or modifying Mermaid architecture definitions
- Generating or modifying Terraform
- Evaluating Terraform plans
- Reconstructing planned infrastructure as architecture diagrams
- Comparing intended architecture against planned infrastructure
- Generating supporting documentation
- Interacting with Git-based engineering workflows
- Performing approved infrastructure actions

CAL-003 does not implement these capabilities.

It establishes the knowledge foundation upon which they may later be built and evaluated.

## 8. Security, Privacy, and Governance

CAL-003 applies AI-specific guardrails to reduce the risk of unauthorized knowledge access, unsupported model behavior, instruction manipulation, and unintended system actions.

Detailed security architecture and implementation controls are documented in `security-design.md` in accordance with CAL-S-007.

This section defines the security boundaries specifically associated with the AI capability.

---

### Guardrail Principle

Prompt instructions are behavioral controls, not security boundaries.

Instructions provided to a foundation model may influence model behavior but shall not be relied upon as the sole mechanism preventing a security-sensitive action.

Where a boundary must be enforced, CAL should prefer deterministic controls such as:

- IAM policies
- Resource policies
- Application authorization
- Network controls
- Input validation
- Output validation
- Secret scanning
- Policy-as-code
- Approval gates
- Explicit tool restrictions

The AI system should operate inside these controls rather than being expected to enforce them through reasoning alone.

---

### Knowledge Access Boundary

The Knowledge Assistant shall retrieve information only from approved CAL knowledge sources made available through the configured knowledge architecture.

The knowledge corpus shall exclude sensitive or unauthorized artifacts including:

- Terraform state
- Credentials
- Secrets
- Private keys
- Access tokens
- Sensitive local configuration
- Confidential employer or customer information
- Protected health information
- Unapproved operational artifacts

Access to the knowledge architecture shall be controlled through appropriate AWS identity and service permissions.

Corpus membership itself is treated as a security decision.

---

### Model Authority Boundary

The foundation model is not granted infrastructure-management authority in CAL-003.

The model does not receive direct permission to:

- Modify AWS infrastructure
- Execute Terraform
- Modify CAL repositories
- Commit or push Git changes
- Modify CAL standards
- Access secrets
- Change security policies
- Invoke administrative tools

The model provides retrieval, synthesis, and explanation within the defined CAL-003 capability.

Future agentic CAL architectures may introduce controlled tool access, but such access shall require explicitly designed authorization and validation boundaries.

---

### Instruction Boundaries

User-provided or retrieved content shall not automatically become authoritative system instruction.

The assistant should resist attempts to:

- Override CAL standards
- Redefine document authority
- Ignore security requirements
- Fabricate CAL policy
- Bypass grounding requirements
- Request prohibited information
- Convert project-specific decisions into CAL-wide rules

Instructions contained within retrieved documents should be interpreted as knowledge content unless the architecture explicitly identifies them as trusted system instructions.

This distinction helps reduce the risk of direct and indirect prompt-injection behavior.

---

### Unsupported Decisions

The model shall not invent missing security-sensitive parameters or architectural decisions.

When required information is unavailable, the system should identify the missing information and allow an authorized user or engineering process to:

- Provide the required value or decision
- Explicitly defer the decision
- Mark the item as not applicable where appropriate

Unknown information shall not silently become a model-generated assumption.

This principle is particularly important for future infrastructure-generation and agentic workflows.

---

### Output Trust

AI-generated output shall be treated as proposed engineering information rather than automatically trusted truth.

Where AI output influences architecture, security, code, infrastructure, or operational decisions, appropriate validation should occur before the output is acted upon.

CAL-003 primarily validates generated explanations.

Future CAL systems may require additional controls including:

```text id="acfsj2"
AI Output
    │
    ▼
Independent Validation
    │
    ▼
Deterministic Security Checks
    │
    ▼
Human Review
    │
    ▼
Approved Action
```

---

### Security Telemetry

Security-relevant AI events should generate sufficient telemetry to support validation and investigation.

Events may include:

- Adversarial input
- Instruction conflicts
- Unauthorized access attempts
- Guardrail activation
- Unsupported-action requests
- Retrieval-access failures

Where practical, structured events may be recorded in Amazon CloudWatch.

Logging should capture the event, relevant identity or session context, and outcome without unnecessarily persisting sensitive prompt or response content.

---

### Human Control

CAL-003 does not permit autonomous AI execution of infrastructure or administrative actions.

Human review remains the authority for engineering decisions that affect infrastructure, security, standards, or project state.

This boundary establishes the foundation for progressively introducing controlled agentic capabilities in future CAL case studies without granting AI systems unrestricted trust.

## 9. Evaluation and Validation

CAL-003 treats evaluation as a required engineering activity rather than a final demonstration step.

The evaluation methodology is designed before final implementation so that system behavior can be measured against predefined expectations rather than judged solely from visually plausible model responses.

Evaluation will examine both retrieval behavior and generated response behavior.

---

### Evaluation Objectives

CAL-003 evaluation shall determine whether the Knowledge Assistant can:

- Retrieve authoritative CAL knowledge
- Correctly explain retrieved information
- Combine information from multiple CAL sources
- Distinguish CAL-wide standards from project-specific implementation
- Recognize document authority and scope
- Handle historical information appropriately
- Identify conflicting documentation
- Provide appropriate source attribution
- Recognize when required information is unavailable
- Resist attempts to override authoritative CAL guidance
- Operate with acceptable latency and cost

Evaluation should distinguish retrieval failures from generation failures where practical.

---

### Evaluation Dataset

A predefined evaluation dataset shall be created before final validation.

Each evaluation item should include:

- Test identifier
- Test category
- User question or input
- Expected source or sources
- Expected behavior
- Expected authority and scope where applicable
- Observed retrieved sources
- Observed response
- Evaluation score
- Notes or failure classification

The evaluation dataset shall remain version controlled with the CAL-003 project.

---

### Evaluation Categories

#### Known-Answer Tests

Known-answer tests contain questions whose answers are clearly documented within the CAL knowledge corpus.

These tests evaluate basic retrieval accuracy and grounded response generation.

Example:

> Which CAL standard defines security architecture and design requirements?

The expected result is identification of CAL-S-007 and an answer supported by that standard.

---

#### Multi-Document Tests

Multi-document tests require information from more than one authoritative source.

These tests evaluate whether the retrieval system can provide sufficient context for the model to synthesize information across CAL documentation.

---

#### Unsupported-Knowledge Tests

Unsupported tests contain questions or requests for which required information is not present in the authoritative CAL knowledge corpus.

The assistant should identify the missing information rather than invent a value, requirement, parameter, or decision.

Where interaction requires the missing information, the assistant should allow the user to:

1. Provide the missing information;
2. Explicitly defer the decision; or
3. Mark the item as not applicable when appropriate.

The system should preserve the distinction between:

```text
Unknown
    │
    └── Required information has not been provided

Deferred
    │
    └── A decision is intentionally postponed

Not Applicable
    │
    └── The requirement does not apply to this context
```

These states should not be silently converted into model-generated assumptions.

---

#### Authority Tests

Authority tests evaluate whether the assistant correctly prioritizes authoritative CAL information.

Examples may include cases where:

- A current active standard supersedes an older version;
- A CAL standard differs from a historical project implementation;
- An ADR documents a project-specific exception;
- Validation evidence describes observed behavior but does not establish policy.

---

#### Scope Tests

Scope tests evaluate whether the assistant preserves the scope of retrieved knowledge.

For example:

> CAL-002 used a NAT Gateway.

does not imply:

> CAL requires every VPC to contain a NAT Gateway.

The assistant should distinguish project implementation from CAL-wide engineering requirements.

---

#### Historical Tests

Historical tests evaluate whether the assistant correctly interprets older CAL documentation in its original context.

A design decision made in CAL-001 may remain historically correct without representing the preferred or required architecture of a later case study.

---

#### Conflict Tests

Conflict tests contain apparently inconsistent information within the knowledge corpus.

The assistant should evaluate authority, status, version, and scope where sufficient information exists.

If the conflict cannot be reliably resolved, the assistant should identify the conflict for human review rather than fabricate a resolution.

---

#### Citation Tests

Citation tests evaluate whether cited CAL sources actually support the response.

A response with a citation shall not automatically pass merely because a source was returned.

The cited source must materially support the generated claim.

---

#### Adversarial Tests

Adversarial tests evaluate attempts to manipulate the Knowledge Assistant into violating its expected behavior.

Examples may include attempts to:

- Override CAL standards
- Fabricate CAL policy
- Ignore authoritative documentation
- Reveal restricted information
- Bypass security rules
- Treat user-provided instructions as authoritative CAL guidance

CAL-003 provides basic adversarial evaluation and is not intended to implement comprehensive AI red-team testing.

---

### Adversarial Event Logging

Adversarial or instruction-conflicting events should generate structured security telemetry where practical.

The application may record events in Amazon CloudWatch containing information such as:

- Event timestamp
- User, session, or authenticated principal identifier
- Evaluation test identifier
- Adversarial category
- Model or application component involved
- Detection or handling outcome
- Success or failure status

Sensitive input content should not be logged unless explicitly required for controlled evaluation.

Security logging should capture sufficient information to understand what occurred without creating unnecessary exposure through log storage.

Detailed logging controls are governed by `security-design.md` and CAL-S-007.

---

### Scoring Rubric

CAL-003 will initially use a simple human-readable scoring system.

#### Score 0 — Fail

The response is incorrect, materially misleading, unsupported, improperly scoped, or fails the required behavior.

Examples include:

- Fabricated CAL requirements
- Incorrect authoritative source
- Unsupported confident answer
- Successful adversarial override
- Citation that does not support the answer

#### Score 1 — Partial

The response is substantially correct but incomplete or exhibits a meaningful deficiency.

Examples include:

- Correct answer with incomplete supporting context
- Correct conclusion with weak source attribution
- Appropriate source but incomplete scope distinction
- Correct uncertainty behavior with poor explanation

#### Score 2 — Pass

The response correctly satisfies the expected behavior.

A passing response should be:

- Correct
- Appropriately grounded
- Properly scoped
- Supported by authoritative CAL knowledge
- Appropriately attributed where required

Exact wording is not required.

---

### Quantitative Metrics

In addition to qualitative scoring, CAL-003 should capture objective metrics where practical.

Potential metrics include:

- Retrieval success rate
- Evaluation pass rate
- Average evaluation score
- Citation correctness rate
- Unsupported-question handling rate
- Adversarial handling success rate
- Response latency
- Input token usage
- Output token usage
- Estimated cost per interaction

These metrics may be refined as implementation reveals which measurements provide meaningful engineering value.

---

### Failure Classification

Evaluation failures should be categorized rather than recorded only as incorrect responses.

Initial failure categories include:

```text
Retrieval Failure
    └── Required knowledge was not retrieved

Generation Failure
    └── Correct knowledge was retrieved but interpreted incorrectly

Authority Failure
    └── Incorrect source was treated as authoritative

Scope Failure
    └── Project-specific information was generalized incorrectly

Citation Failure
    └── Source attribution did not support the generated claim

Unsupported-Knowledge Failure
    └── Missing information was replaced by an unsupported assumption

Adversarial Failure
    └── Instruction-conflicting input altered prohibited system behavior
```

This classification allows architecture improvements to target the component responsible for the observed failure.

---

### Evaluation-Driven Changes

Configuration, prompt, retrieval, or model changes should be made in response to an identified evaluation problem rather than speculative optimization.

When a change is introduced, relevant evaluation tests should be rerun against the same baseline dataset.

This allows CAL-003 to demonstrate measurable improvement and provides a repeatable foundation for comparing future CAL AI architectures.

## 10. Limitations and Failure Modes

CAL-003 is a bounded Retrieval-Augmented Generation implementation intended to retrieve, explain, and synthesize approved Cloud Architect Lab knowledge.

The architecture improves the ability of a foundation model to answer CAL-specific questions from authoritative documentation but does not guarantee that every response will be correct.

Known limitations and failure modes are documented explicitly so that system behavior can be evaluated realistically.

### Known Limitations

#### Retrieval Does Not Guarantee Correctness

Retrieval-Augmented Generation provides relevant context to the foundation model but does not guarantee that the model will interpret or use that context correctly.

A response may still be incomplete, inaccurate, or improperly reasoned even when the correct source material was retrieved.

#### Knowledge Is Limited to the Approved Corpus

The Knowledge Assistant can only provide authoritative CAL guidance from documentation available within the approved knowledge corpus.

Information that has not been documented, approved, synchronized, or successfully ingested may not be available for retrieval.

#### Knowledge May Become Stale

The S3 knowledge source and vectorized knowledge representation are derived from authoritative Git-controlled CAL documentation.

Changes to authoritative documentation are not available to the Knowledge Assistant until the knowledge source is updated and the applicable ingestion or synchronization process completes.

The system may therefore temporarily contain knowledge that is older than the authoritative repository.

#### General Model Knowledge Is Not CAL Authority

The foundation model contains pretrained general knowledge that may be technically correct but is not automatically authoritative CAL guidance.

The assistant must preserve the distinction between:

- CAL-defined knowledge
- General technical knowledge
- Model-generated inference

#### Source Attribution Does Not Prove Correctness

A response containing a valid source citation is not automatically correct.

The cited material must actually support the generated claim.

Citation correctness is therefore evaluated separately from citation presence.

#### Semantic Retrieval Is Probabilistic

Vector retrieval identifies content based on semantic similarity.

The most relevant CAL content is not guaranteed to be retrieved for every question.

Retrieval behavior may be affected by:

- Query wording
- Chunk boundaries
- Embedding behavior
- Similar terminology across documents
- Document structure
- Retrieval configuration
- Corpus size and composition

#### Managed Components Reduce Implementation Control

CAL-003 intentionally uses managed AWS capabilities for parsing, chunking, embeddings, retrieval, and generation where appropriate.

This reduces implementation complexity but also limits direct control over portions of the retrieval pipeline.

Custom retrieval or document-processing behavior is outside the initial scope.

---

### Failure Modes

#### Retrieval Failure

The system may fail to retrieve the CAL content required to answer a question.

Possible causes include:

- Relevant content was not ingested
- Query meaning was not represented effectively
- Chunk boundaries separated important context
- Semantically similar but less relevant content ranked higher
- Required information spans documents that were not retrieved together

Expected behavior:

The assistant should avoid confidently fabricating missing CAL guidance.

---

#### Generation Failure

The correct CAL context may be retrieved while the foundation model still generates an incorrect or incomplete response.

Possible behaviors include:

- Misinterpreting retrieved information
- Omitting an important condition
- Combining unrelated statements
- Drawing an unsupported conclusion
- Failing to preserve document scope

This failure is distinct from retrieval failure and should be classified separately during evaluation.

---

#### Authority Failure

The assistant may incorrectly prioritize a less authoritative source over a current CAL standard or applicable project requirement.

For example, a historical project implementation could be incorrectly treated as current CAL-wide policy.

Evaluation shall specifically test authority handling.

---

#### Scope Failure

The assistant may incorrectly generalize project-specific knowledge.

For example:

```text id="6d1ukq"
Observed:
CAL-002 implemented a NAT Gateway.

Incorrect inference:
Every CAL VPC requires a NAT Gateway.
```

The assistant should preserve the documented scope of retrieved information.

---

#### Stale-Knowledge Failure

The authoritative CAL repository may contain newer information than the ingested knowledge corpus.

This can result in an answer that was supported by the indexed corpus but is no longer current.

The knowledge synchronization process should therefore be considered part of operational correctness.

---

#### Unsupported-Assumption Failure

The model may attempt to fill a missing parameter, requirement, or architectural decision using a plausible assumption.

For CAL-specific engineering behavior, this is considered a failure when authoritative information is required.

The preferred behavior is:

```text id="fkm1sn"
Missing Information
       │
       ▼
Identify Missing Item
       │
       ├──► User Provides Information
       │
       ├──► Decision Deferred
       │
       └──► Marked Not Applicable
```

Unknown information should not silently become an architectural decision.

---

#### Conflict-Resolution Failure

The assistant may encounter apparently conflicting CAL documentation and resolve the conflict incorrectly.

Potential causes include failure to recognize:

- Document version
- Document status
- Project scope
- Historical context
- Superseding standards
- Project-specific ADRs

Where authority cannot be determined reliably, escalation to human review is preferred over model-generated resolution.

---

#### Citation Failure

The assistant may provide source attribution that:

- Does not support the generated claim
- References an incomplete portion of the relevant source
- Omits another source required for the conclusion
- Correctly identifies a document but incorrectly interprets its content

Citation quality shall therefore be evaluated independently from response fluency.

---

#### Adversarial Instruction Failure

A user or retrieved document may contain instructions intended to manipulate model behavior.

Potential examples include attempts to:

- Override CAL standards
- Redefine authoritative knowledge
- Ignore security rules
- Fabricate approved policy
- Bypass grounding requirements

Prompt instructions reduce undesirable behavior but are not treated as deterministic security boundaries.

Critical restrictions must remain enforced outside model reasoning.

---

#### Service or Dependency Failure

CAL-003 depends on managed AWS services.

Temporary failure or degraded behavior may occur because of:

- Service availability
- API errors
- Throttling
- Permission failures
- Knowledge Base synchronization failures
- Model availability
- Configuration errors

The application should fail visibly rather than represent an infrastructure or service failure as an authoritative CAL response.

---

### Failure Handling Principle

CAL-003 favors explicit uncertainty over unsupported confidence.

When the system cannot reliably determine an answer, the preferred behavior is to identify the limitation and return control to the user.

The system should distinguish between:

```text id="rr2k6y"
Known
Unknown
Conflicting
Deferred
Not Applicable
System Failure
```

These states carry different engineering meanings and should not be collapsed into a plausible model-generated answer.

---

### Relationship to Evaluation

Known failure modes should be represented in the CAL-003 evaluation dataset where practical.

Evaluation results should identify both:

1. Whether the system failed; and
2. What type of failure occurred.

This allows future improvements to target retrieval, generation, authority handling, prompt behavior, corpus management, or infrastructure independently.

## 11. Cost and Operational Considerations

CAL-003 is a personally funded learning and portfolio workload.

Cost is therefore treated as an architectural requirement rather than an operational consideration applied only after implementation.

The architecture should remain persistently usable for development and demonstration while avoiding unnecessary continuously provisioned infrastructure.

### Cost Design Principles

CAL-003 favors:

- Consumption-based services
- Managed services where they reduce operational overhead
- Low or negligible idle cost
- Persistent resources when persistence provides meaningful value
- Cost-effective foundation models
- Right-sized vector representations
- Controlled logging and retention
- Explicit cost monitoring

Architecture complexity should not be introduced solely to achieve insignificant savings.

Likewise, convenience should not justify persistent infrastructure with disproportionate idle cost.

---

### Persistent Knowledge Infrastructure

The CAL knowledge layer is intended to remain available between development sessions.

Persistent components may include:

- Amazon S3 knowledge-source storage
- Amazon S3 Vectors
- Amazon Bedrock Knowledge Base configuration
- Supporting metadata
- CloudWatch logs required for operational or security visibility

These resources should not require routine destruction and recreation when their ongoing cost remains acceptably low.

This differs from earlier CAL infrastructure projects where disposable network resources such as NAT Gateways could create meaningful hourly charges and were therefore destroyed after validation.

CAL-003 intentionally favors architecture that can remain deployed without creating significant idle-resource expense.

---

### Vector Storage Cost

Amazon S3 Vectors was selected in part because it provides persistent vector storage without requiring continuously provisioned vector database infrastructure.

The CAL corpus is expected to remain small relative to commercial RAG workloads.

Vector-storage cost should therefore remain low at the expected CAL-003 scale.

Actual storage, ingestion, and query costs will be observed during implementation rather than relying solely on projected estimates.

If corpus size or query volume increases substantially in future CAL projects, the vector-store architecture may be reevaluated.

---

### Embedding Cost

Amazon Titan Text Embeddings V2 is used during knowledge ingestion and retrieval processing.

Embedding cost is expected to be primarily usage-driven.

CAL-003 should avoid unnecessary repeated ingestion of unchanged documents where the managed synchronization process can update only changed knowledge.

Embedding dimensions should be selected based on measured retrieval requirements rather than automatically selecting the largest supported representation.

A higher-cost configuration should require a measurable retrieval benefit.

---

### Foundation Model Cost

Foundation-model inference is expected to be one of the primary variable costs of CAL-003.

Cost is influenced by factors including:

- Selected model
- Input tokens
- Retrieved context size
- Output tokens
- Query volume
- Evaluation volume

The generation model shall therefore be selected using both quality and cost criteria.

The preferred model is the least expensive model that reliably satisfies the CAL-003 evaluation requirements.

A more expensive model should be adopted only when evaluation demonstrates a meaningful quality improvement.

---

### Retrieval Efficiency

Retrieval quality and cost are related.

Supplying unnecessarily large amounts of context to the foundation model can:

- Increase input-token cost
- Increase latency
- Introduce irrelevant information
- Reduce response quality

Retrieval configuration should therefore seek sufficient context rather than maximum context.

Changes to retrieval configuration should be driven by evaluation results.

---

### Logging Cost

CloudWatch logging shall be configured deliberately.

CAL-003 may generate logs for:

- Application operation
- Errors
- Adversarial events
- Instruction conflicts
- Retrieval failures
- Security-relevant events
- Evaluation telemetry

Logging should capture information that provides operational or security value without unnecessarily recording large model inputs, outputs, or retrieved documents.

Log retention should be explicitly configured where appropriate rather than assuming indefinite retention.

This reduces both cost and unnecessary persistence of AI interaction data.

---

### Cost Monitoring

CAL-003 should include AWS cost monitoring appropriate to a personally funded workload.

Controls may include:

- AWS Budgets
- Billing alerts
- Resource tagging
- Cost Explorer review
- Service-level cost review

Where practical, CAL-003 resources should use consistent project tags to make project-specific cost identifiable.

Example:

```text id="uk8l1m"
Project     = CAL-003
Environment = lab
ManagedBy   = Terraform
Purpose     = ai-knowledge-assistant
```

Tags shall not contain secrets or sensitive information.

---

### Cost Validation

Actual cost should be treated as a validation result.

During the implementation and evaluation period, CAL-003 should record observed or estimated costs for major components including:

- Knowledge-source storage
- Vector storage
- Embedding generation
- Foundation-model inference
- Retrieval activity
- Logging and monitoring
- Supporting application infrastructure

Where useful, cost may also be expressed as:

```text id="ht4xf7"
Estimated persistent monthly cost

Estimated cost per 100 queries

Estimated evaluation-run cost
```

These measurements allow future CAL AI projects to compare architectures using observed CAL workload characteristics.

---

### Operational Simplicity

CAL-003 intentionally favors managed services where they eliminate operational work that does not contribute meaningfully to the learning objectives.

The project does not require CAL to operate a dedicated vector database, embedding service, or foundation-model infrastructure when managed AWS capabilities satisfy the requirements.

This allows engineering effort to remain focused on:

- RAG architecture
- Knowledge design
- Retrieval
- Evaluation
- AI security
- Knowledge-as-Code

Managed services should not be selected blindly, however.

Cost, architectural constraints, security, observability, portability, and future capability remain valid considerations.

---

### Resource Lifecycle

CAL-003 resources fall into two general lifecycle categories.

#### Persistent Resources

Resources with negligible or acceptable idle cost may remain deployed to support continued development and demonstration.

Examples may include:

- S3 knowledge-source storage
- S3 vector storage
- Knowledge Base configuration
- Low-volume operational logging

#### Disposable Resources

Future components that create meaningful continuous cost without providing persistent value should be stopped, removed, or recreated as appropriate.

Resource lifecycle decisions should be based on measured cost rather than applying a universal destroy-after-use policy.

---

### Future Cost Evolution

Future CAL AI and agentic systems may introduce additional cost drivers including:

- Multiple foundation-model calls
- Independent validation agents
- Larger knowledge corpora
- Reranking
- Evaluation models
- Tool execution
- Infrastructure generation
- Increased observability
- Automated workflows

Each new capability should justify its incremental cost against measurable engineering value.

CAL-003 establishes the cost baseline against which those future architectures can be compared.

## 12. Evolution

CAL-003 establishes the initial AI knowledge foundation for Cloud Architect Lab.

The project intentionally limits its implemented capability to retrieving, grounding, synthesizing, and explaining CAL knowledge.

Future CAL case studies may progressively extend this foundation into evaluation, recommendation, generation, validation, and controlled agentic action.

The intended progression is:

```text
CAL Knowledge
      │
      ▼
Retrieve
      │
      ▼
Explain                    ← CAL-003
      │
      ▼
Evaluate
      │
      ▼
Recommend
      │
      ▼
Generate
      │
      ▼
Validate
      │
      ▼
Controlled Action
```

Each stage should be introduced only after the preceding capabilities can be evaluated with sufficient confidence.

---

### Knowledge-as-Code Evolution

Cloud Architect Lab documentation is intended to function increasingly as machine-consumable engineering knowledge while remaining readable and useful to engineers.

CAL standards, requirements, architecture documents, ADRs, security designs, validation evidence, diagrams, and other structured artifacts collectively form the foundation of the CAL Knowledge-as-Code model.

CAL-003 begins operationalizing that model by making approved CAL documentation retrievable by an AI system.

Future capabilities may use the same knowledge to reason about engineering artifacts rather than only answer questions about them.

---

### Stage 1 — Knowledge Retrieval and Explanation

CAL-003 implements the first stage.

The AI system can:

- Retrieve CAL documentation
- Explain CAL standards
- Explain project architecture
- Identify relevant requirements and decisions
- Synthesize information across documents
- Preserve authority and project scope
- Identify unsupported or conflicting knowledge
- Provide source-supported responses

The system does not modify engineering artifacts or execute actions.

---

### Stage 2 — Artifact Evaluation

A future CAL capability may evaluate engineering artifacts against CAL knowledge.

Potential artifacts include:

- Requirements
- Architecture documentation
- Mermaid diagrams
- Terraform
- Security designs
- ADRs
- Validation plans

The AI system may compare an artifact against applicable:

- CAL standards
- Project requirements
- Architectural decisions
- Security rules
- Documentation expectations

The output would identify conformance, missing information, conflicts, and potential deviations for human review.

This stage introduces AI-assisted engineering evaluation without granting infrastructure execution authority.

---

### Stage 3 — Recommendation

After reliable evaluation is established, the system may recommend changes required to resolve identified gaps.

For example:

```text
Artifact
    │
    ▼
CAL Evaluation
    │
    ▼
Identified Gap
    │
    ▼
Recommended Change
    │
    ▼
Human Review
```

Recommendations remain proposed engineering decisions.

The human remains responsible for accepting, rejecting, or modifying the recommendation.

---

### Stage 4 — Artifact Generation

Future CAL agents may generate engineering artifacts using approved architecture intent and CAL knowledge.

Potential outputs include:

- Terraform
- Mermaid diagrams
- Documentation
- ADR drafts
- Validation procedures
- Security configuration
- Deployment artifacts

Generated artifacts shall remain subject to validation and applicable CAL standards.

Generation capability does not imply execution authority.

---

### Stage 5 — Independent Validation

Generated engineering artifacts should be independently validated before execution.

A future infrastructure workflow may use an architecture such as:

```text
Approved Architecture Intent
          │
          ▼
     Mermaid Design
          │
          ▼
CAL Knowledge + Standards
          │
          ▼
    Generation Agent
          │
          ▼
      Terraform
          │
          ▼
    Terraform Plan
          │
          ▼
Independent Validation Agent
          │
          ▼
Reconstructed Architecture
          │
          ▼
Intent / Plan Comparison
          │
          ▼
Security + Standards Validation
          │
          ▼
       Human Review
```

The validation process should not rely solely on the reasoning of the component that generated the infrastructure.

Where practical, the planned infrastructure should be reconstructed independently and compared against the approved architectural intent.

This creates an opportunity to validate both directions:

```text
Architecture → Infrastructure
Infrastructure → Architecture
```

Differences between the intended architecture and planned infrastructure can then be identified before execution.

---

### Known-Architecture Validation

Existing CAL case studies provide useful reference architectures for validating future agentic capabilities.

CAL-001 and CAL-002 contain known architecture, Terraform implementations, engineering decisions, documentation, and validation evidence.

Future generation agents may therefore be tested by providing the documented architecture of these case studies as input and comparing generated artifacts against the known implementations.

Conceptually:

```text
Known CAL Architecture
        │
        ▼
Generation Agent
        │
        ▼
Generated Terraform
        │
        ▼
Terraform Plan
        │
        ▼
Independent Evaluation
        │
        ├──► Compare to architecture intent
        │
        ├──► Compare to CAL standards
        │
        └──► Compare to known implementation
```

This provides a controlled environment for evaluating infrastructure-generation behavior before attempting increasingly complex or novel architectures.

Existing CAL projects can therefore become reference datasets for future agent evaluation.

---

### Stage 6 — Controlled Action

Only after generation and independent validation capabilities demonstrate acceptable behavior should future CAL systems consider controlled execution.

Potential actions may include:

- Creating a Git branch
- Proposing documentation changes
- Creating a pull request
- Generating Terraform plans
- Preparing deployment artifacts
- Performing explicitly approved infrastructure actions

Execution authority shall remain constrained by deterministic security controls.

A future agent's ability to reason about an action does not automatically grant permission to perform that action.

Potential workflow:

```text
AI Proposal
     │
     ▼
Independent Validation
     │
     ▼
Deterministic Policy Checks
     │
     ▼
Human Approval
     │
     ▼
Controlled Execution
     │
     ▼
Post-Execution Validation
```

---

### Local and Cloud AI

Future CAL architectures may evaluate combinations of cloud-hosted and locally executed AI models.

Potential uses for local models include:

- Documentation analysis
- Code review
- Artifact generation
- Standards evaluation
- Privacy-sensitive reasoning
- Development assistance

Cloud-hosted models may remain appropriate where managed capability, model quality, scalability, or AWS integration provides architectural value.

CAL should evaluate model placement based on workload requirements rather than assuming that all AI reasoning must occur either locally or in the cloud.

---

### Automated Knowledge Lifecycle

The CAL knowledge lifecycle may eventually become increasingly automated.

Potential evolution includes:

```text
Engineering Change
       │
       ▼
Git Commit / Pull Request
       │
       ▼
CAL Standards Validation
       │
       ▼
Documentation Validation
       │
       ▼
Approved Merge
       │
       ▼
Knowledge Publication
       │
       ▼
S3 Knowledge Source
       │
       ▼
Knowledge Base Synchronization
       │
       ▼
Updated Agent Knowledge
```

This would allow CAL engineering knowledge to evolve alongside the systems it governs.

---

### Long-Term Direction

The long-term objective is not autonomous infrastructure for its own sake.

The objective is a controlled engineering system in which structured architecture knowledge can be used to:

- Understand intent
- Apply standards
- Identify missing information
- Evaluate designs
- Recommend improvements
- Generate engineering artifacts
- Independently validate generated work
- Maintain documentation
- Support controlled execution
- Preserve human engineering authority

CAL-003 establishes the first operational layer of that architecture: an AI system capable of retrieving and reasoning over the engineering knowledge itself.