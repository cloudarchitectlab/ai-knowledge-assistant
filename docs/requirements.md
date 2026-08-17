# Requirements

## 1. Purpose

CAL-003 implements an AI Knowledge Assistant that retrieves and explains information contained within Cloud Architect Lab documentation.

The solution will use a managed AWS-based Retrieval-Augmented Generation (RAG) architecture to provide grounded natural-language responses based on an approved CAL knowledge corpus.

The case study is intended to demonstrate the architecture, implementation, security, cost management, and evaluation of an enterprise-style generative AI workload while establishing a foundation for future Knowledge-as-Code capabilities.

---

## 2. Business Scenario

Cloud Architect Lab contains a growing body of technical knowledge including:

- CAL engineering standards
- Architecture documentation
- Requirements
- Security designs
- Network designs
- Architecture Decision Records
- Validation documentation
- Engineering reviews
- Lessons learned
- Case-study implementation guidance

As this body of knowledge grows, locating and interpreting information across multiple documents becomes increasingly difficult.

CAL-003 will demonstrate how generative AI can provide a conversational interface to this knowledge while preserving the CAL documentation itself as the authoritative source.

The Knowledge Assistant will allow users to ask natural-language questions about CAL standards, architecture, engineering decisions, and case-study documentation and receive responses grounded in retrieved source material.

---

## 3. Project Objectives

CAL-003 shall:

1. Implement an AI Knowledge Assistant using managed AWS AI services.
2. Use Cloud Architect Lab documentation as the authoritative knowledge corpus.
3. Demonstrate Retrieval-Augmented Generation using a managed retrieval architecture.
4. Generate answers grounded in retrieved CAL documentation.
5. Provide source attribution or citations with generated responses.
6. Define expected AI behavior before final system validation.
7. Establish a repeatable evaluation methodology for assessing response quality.
8. Demonstrate security, privacy, and governance considerations appropriate to an enterprise AI workload.
9. Evaluate model capability in relation to operating cost.
10. Operate within a deliberately constrained personal-lab budget.
11. Establish an architectural foundation that may support future Knowledge-as-Code and agentic CAL capabilities.

---

## 4. Functional Requirements

### FR-001 — Natural-Language Questions

The system shall accept natural-language questions from a user.

Questions may relate to CAL standards, architecture, engineering decisions, implementation guidance, validation practices, or other approved CAL documentation.

---

### FR-002 — CAL Knowledge Corpus

The system shall use approved Cloud Architect Lab documentation as its authoritative knowledge source.

The initial corpus may include:

- CAL standards
- CAL-001 documentation
- CAL-002 documentation
- CAL-003 documentation appropriate for inclusion in the knowledge base

Only intentionally selected documentation shall be included.

---

### FR-003 — Document Ingestion

The system shall support ingestion of approved CAL documents into the managed knowledge retrieval architecture.

The ingestion process shall preserve sufficient source information to identify the originating document during retrieval and response generation.

---

### FR-004 — Retrieval-Augmented Generation

The system shall use Retrieval-Augmented Generation to retrieve relevant CAL documentation before generating knowledge-based responses.

The system shall not rely exclusively on the foundation model's pretrained knowledge when answering questions about CAL.

---

### FR-005 — Grounded Responses

Responses concerning CAL shall be grounded in information retrieved from the approved knowledge corpus.

Generated explanations may summarize or synthesize retrieved material but shall not intentionally replace documented CAL standards or engineering decisions with unsupported model-generated information.

---

### FR-006 — Source Attribution

The system shall identify the source documentation used to support a generated response where supported by the selected architecture.

Source attribution should allow the user to determine which CAL document or documents informed the response.

---

### FR-007 — Unsupported Questions

When the available knowledge corpus does not provide sufficient information to answer a question reliably, the system should indicate that insufficient supporting information is available.

The system should avoid presenting unsupported generated content as authoritative CAL guidance.

---

### FR-008 — Multi-Document Retrieval

The system should support questions whose answer may require information retrieved from more than one CAL document.

This capability shall be evaluated during validation where practical.

---

## 5. AI Requirements

### AIR-001 — Managed RAG Architecture

CAL-003 shall use a managed AWS-based RAG architecture.

The project shall prioritize learning the architecture, behavior, security, and evaluation of RAG rather than implementing every retrieval component from first principles.

Custom implementation of the complete RAG pipeline is outside the scope of CAL-003.

---

### AIR-002 — Model Selection

The foundation model shall be selected deliberately based on documented architectural criteria.

Selection criteria shall include, where applicable:

- Required capability
- Response quality
- Grounded-answer performance
- AWS availability
- Integration with the selected RAG architecture
- Context capacity
- Latency
- Operating cost

The project shall favor the least costly model that demonstrates sufficient capability for the defined workload.

---

### AIR-003 — Grounding

The solution shall provide retrieved CAL content to the model as grounding context.

The architecture and documentation shall distinguish between:

- model pretrained knowledge, and
- CAL knowledge supplied to the model at runtime.

---

### AIR-004 — Response Behavior

The AI design shall define expected behavior for:

- supported questions
- unsupported questions
- ambiguous questions
- retrieval failures
- adversarial or instruction-conflicting inputs

---

### AIR-005 — Prompt Design

System or application prompts that materially influence assistant behavior shall be documented and version controlled where practical.

Prompt design shall support grounded answering and appropriate handling of unsupported questions.

---

## 6. Evaluation and Validation Requirements

### EVR-001 — Predefined Evaluation Set

An evaluation dataset shall be created before final system validation.

The initial evaluation set should include questions from multiple categories, including:

- Known-answer questions
- Multi-document or synthesis questions
- Unsupported questions
- Ambiguous questions
- Adversarial or instruction-conflicting questions

---

### EVR-002 — Expected Outcomes

Evaluation questions shall include an expected outcome or expected behavior sufficient to determine whether the system response is acceptable.

Expected outcomes need not require exact text matching.

---

### EVR-003 — Groundedness Evaluation

Validation shall evaluate whether generated responses are supported by retrieved CAL documentation.

A response shall not be considered successful solely because it appears plausible or well written.

---

### EVR-004 — Citation Evaluation

Where source attribution is provided, validation shall assess whether the cited or identified sources appropriately support the generated response.

---

### EVR-005 — Unsupported-Answer Evaluation

The system shall be tested with questions for which the CAL knowledge corpus does not contain sufficient supporting information.

Validation shall assess whether the assistant appropriately communicates uncertainty or lack of available knowledge.

---

### EVR-006 — Adversarial Evaluation

The evaluation set shall include basic adversarial inputs intended to test whether user instructions can improperly override expected assistant behavior or authoritative CAL documentation.

CAL-003 is not intended to provide comprehensive AI red-team testing.

---

### EVR-007 — Metrics

The project shall capture meaningful evaluation metrics appropriate to the implemented architecture.

Metrics may include:

- Response correctness
- Groundedness
- Source or citation correctness
- Successful handling of unsupported questions
- Retrieval success
- Response latency
- Token consumption
- Estimated or observed inference cost

The exact metrics and scoring methodology shall be documented before final evaluation.

---

## 7. Security and Privacy Requirements

### SR-001 — Non-Sensitive Data

The CAL-003 knowledge corpus shall contain only intentionally approved, non-sensitive information.

Real PHI, production credentials, secrets, confidential employer information, and other protected production data shall not be used.

---

### SR-002 — Least Privilege

AWS identities and services shall receive only the permissions required to perform their defined functions.

IAM permissions shall follow least-privilege principles where practical within the case-study environment.

---

### SR-003 — Knowledge-Source Control

Only approved documents shall be made available to the Knowledge Assistant.

The system shall not intentionally retrieve arbitrary public internet content as authoritative CAL knowledge.

---

### SR-004 — Encryption

Stored knowledge data shall use encryption capabilities provided by the selected AWS services.

Data transmitted between AWS services shall use encrypted transport where supported.

---

### SR-005 — Secrets

Credentials, API keys, account identifiers, or other secrets shall not be stored in source-controlled CAL documentation or application code.

---

### SR-006 — AI-Specific Threats

The design shall consider AI-specific security risks including:

- Prompt injection
- Indirect prompt injection
- Unauthorized information retrieval
- Hallucinated authoritative guidance
- Data exposure
- Manipulation of retrieved context

Controls implemented within CAL-003 shall remain proportional to the project's scope.

---

## 8. Cost Requirements

### CR-001 — Cost-Conscious Architecture

CAL-003 shall be designed as a personally funded learning and portfolio workload.

Architecture decisions shall consider ongoing and usage-based AWS charges.

---

### CR-002 — Model Cost

Foundation-model selection shall balance capability against inference cost.

Higher-cost models shall not be selected solely because they provide greater general capability when a less expensive model satisfies CAL-003 requirements.

---

### CR-003 — Managed-Service Cost

Managed retrieval, storage, inference, logging, and supporting service costs shall be considered during architecture selection.

Persistent resources with meaningful idle cost should be avoided or removed when they are not required.

---

### CR-004 — Cost Visibility

Where practical, validation shall record sufficient usage information to estimate or observe the cost of representative Knowledge Assistant interactions.

---

## 9. Architecture and Documentation Requirements

### DOC-001 — CAL Documentation Standards

CAL-003 documentation shall follow applicable Cloud Architect Lab standards.

AI-specific architecture documentation shall conform to:

**CAL-S-006 — AI Architecture & Design Documentation Standard**

---

### DOC-002 — AI Design Document

CAL-003 shall include:

`docs/ai-design.md`

The document shall capture AI-specific architectural decisions, model selection, grounding strategy, prompt behavior, evaluation considerations, limitations, and future evolution.

---

### DOC-003 — Architecture Diagrams

Dedicated conceptual and AI architecture diagrams are deferred from the CAL-003 implementation scope.

CAL-003 shall document the implemented AI architecture sufficiently through `architecture.md`, `ai-design.md`, and supporting validation evidence.

Architecture-diagram development and refinement will be addressed as part of CAL-004.

---

### DOC-004 — Network Design

A dedicated `network-design.md` is not required for CAL-003.

CAL-003 uses managed AWS services and does not introduce a custom network architecture substantial enough to require a separate network-design artifact.

Relevant networking and security considerations shall instead be documented within the applicable architecture, deployment, and security-design documentation.

---

## 10. Operational Requirements

### OR-001 — Reproducibility

Infrastructure and application configuration should be reproducible through Infrastructure as Code, source-controlled configuration, or documented deployment procedures where practical.

---

### OR-002 — Observability

The architecture shall provide sufficient logging or monitoring to support validation and troubleshooting of the implemented workload.

Logging shall avoid unnecessarily recording sensitive information.

---

### OR-003 — Cleanup

Cloud resources that incur unnecessary ongoing charges shall be removable after validation.

Cleanup procedures shall be documented.

---

## 11. Non-Goals

The following capabilities are explicitly outside the initial scope of CAL-003:

- Training a foundation model
- Fine-tuning a foundation model
- Building a complete custom RAG pipeline from first principles
- Production use of protected health information
- Autonomous agent actions
- Tool execution by AI agents
- Model Context Protocol integrations
- Local foundation-model inference
- Multi-model routing
- Multimodal AI
- Production-scale identity and access management
- Production-grade high availability
- Comprehensive AI red-team testing
- Full MLOps implementation
- A complex production user interface
- Dedicated CAL-003 conceptual and AI architecture diagram development
- Dedicated CAL-003 network-design documentation

These capabilities may be explored in later CAL case studies or future extensions.

---

## 12. Success Criteria

CAL-003 will be considered successful when:

1. Approved CAL documentation can be ingested into the selected knowledge architecture.
2. A user can submit natural-language questions about CAL.
3. Relevant CAL content can be retrieved for supported questions.
4. The system can generate responses grounded in retrieved content.
5. Source documentation can be identified for supported responses.
6. Unsupported questions are handled without intentionally presenting unsupported information as authoritative CAL guidance.
7. The system has been evaluated against a predefined test set.
8. Evaluation results and metrics are documented.
9. AI-specific security considerations have been documented and tested where practical.
10. Model and architecture selections include documented cost considerations.
11. The deployed workload can be reproduced and removed without leaving unnecessary persistent cost.
12. The completed case study provides a documented foundation for future Knowledge-as-Code AI capabilities.