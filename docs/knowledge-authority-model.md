# CAL-003 Knowledge Authority Model

## 1. Purpose

The CAL-003 Knowledge Authority Model defines how Cloud Architect Lab classifies knowledge and determines which classes of knowledge should be preferred for different types of user questions.

The model is intended to prevent retrieval behavior from depending on fixed document rankings or hard-coded assumptions such as "requirements always outrank lessons learned."

Instead, CAL-003 separates:

- what a document is
- what authority role its knowledge carries
- what the user is asking
- which authority classes are appropriate for that intent
- how semantic retrieval ranks relevant knowledge within the eligible set

The model is designed to remain configurable so that future CAL workloads can adjust retrieval behavior as requirements, knowledge sources, and AI capabilities evolve.

---

## 2. Architectural Principle

CAL-003 treats semantic relevance and knowledge authority as separate dimensions.

Semantic retrieval answers:

> Which knowledge is most semantically relevant to the question?

Authority policy answers:

> Which kinds of knowledge are appropriate to consider for this question?

The resulting retrieval flow is:

    User Question
         ↓
    Query Intent
         ↓
    Authority Policy
         ↓
    Eligible Authority Classes
         ↓
    Metadata Filtering
         ↓
    Semantic Vector Retrieval
         ↓
    Retrieved Evidence
         ↓
    Grounded Response

Authority therefore constrains or guides the retrieval domain without replacing semantic similarity.

---

## 3. Authority Classes

CAL-003 defines the following initial authority classes.

### Normative

Defines what must, should, or must not be true.

Typical sources include:

- CAL standards
- requirements
- policies
- mandatory controls

Examples:

- required system behavior
- security requirements
- validation requirements
- documentation requirements

---

### Decisional

Records an approved engineering or architectural choice and its rationale.

Typical sources include:

- Architecture Decision Records
- engineering decision logs
- approved design decisions

Examples:

- why S3 Vectors was selected
- why a managed RAG architecture was selected
- why a particular embedding model was selected
- why a capability was intentionally deferred

---

### Descriptive

Describes the current approved architecture, system behavior, or implementation design.

Typical sources include:

- architecture documents
- AI design documents
- network designs
- security designs

Examples:

- how the retrieval architecture works
- how components interact
- what services are deployed
- how data flows through the system

---

### Evidentiary

Records observed behavior, validation results, or other evidence about the implemented system.

Typical sources include:

- validation documents
- test results
- benchmark results
- screenshots
- recorded measurements

Examples:

- whether metadata filtering worked
- whether ingestion completed successfully
- retrieved similarity scores
- validation pass/fail results

---

### Procedural

Explains how an approved activity is performed.

Typical sources include:

- deployment documentation
- operational procedures
- runbooks
- implementation instructions

Examples:

- how to deploy CAL-003
- how to start an ingestion job
- how to synchronize knowledge sources
- how to run a validation test

---

### Structural

Defines the approved structure, organization, or form of a CAL artifact without independently establishing engineering requirements, implementation state, or observed evidence.

Typical sources include:

- document templates
- approved artifact skeletons
- standardized document structures

Examples:

- AI design template
- architecture template
- requirements template
- validation template

Structural knowledge is intended to guide creation and organization of CAL artifacts.

It does not independently establish what a system must do. Requirements and standards remain normative authority for mandatory behavior and engineering constraints.

---

### Reflective

Captures lessons, observations, retrospective conclusions, and discovered tradeoffs.

Typical sources include:

- lessons learned
- retrospectives
- engineering observations

Examples:

- what was discovered during implementation
- unexpected platform behavior
- tradeoffs observed during validation
- recommendations for future case studies

Reflective knowledge may be highly relevant without being authoritative for requirements, approved decisions, or current architecture.

---

## 4. Authority Is Not a Universal Ranking

Authority classes do not define a fixed global order.

CAL-003 does not assume:

    normative = 100
    decisional = 80
    descriptive = 60
    evidentiary = 40
    reflective = 20

Such a model would incorrectly assume that one class of knowledge is always more important than another.

Instead, authority depends on query intent.

For example:

- normative knowledge is highly appropriate when asking what CAL requires
- decisional knowledge is highly appropriate when asking why an architectural choice was made
- evidentiary knowledge is highly appropriate when asking whether a capability was validated
- reflective knowledge is highly appropriate when asking what was learned

The same document may therefore be more or less useful depending on the purpose of the question.

---

## 5. Query Intent Classes

CAL-003 defines the following initial query-intent categories.

### Governance

Questions about requirements, standards, policies, or mandatory behavior.

Example:

> What does CAL require for AI retrieval validation?

Primary authority:

    normative

Supporting authority:

    decisional

---

### Decision Rationale

Questions about why an engineering or architecture choice was made.

Example:

> Why did CAL-003 choose S3 Vectors instead of a full vector database?

Primary authority:

    decisional

Supporting authority:

    normative
    descriptive

---

### Architecture Explanation

Questions about how the system is designed or how components interact.

Example:

> How does CAL-003 perform knowledge retrieval?

Primary authority:

    descriptive

Supporting authority:

    decisional
    normative

---

### Validation Evidence

Questions about whether a requirement, capability, or behavior was successfully demonstrated.

Example:

> Did CAL-003 successfully validate metadata filtering?

Primary authority:

    evidentiary

Supporting authority:

    normative
    descriptive

---

### Implementation Guidance

Questions about how to perform an approved implementation or operational task.

Example:

> How do I start a Bedrock Knowledge Base ingestion job for CAL-003?

Primary authority:

    procedural

Supporting authority:

    descriptive
    normative

---

### Lessons and Tradeoffs

Questions about observations, lessons learned, limitations, or tradeoffs discovered during implementation.

Example:

> What did CAL-003 learn about adding metadata to previously indexed documents?

Primary authority:

    reflective

Supporting authority:

    decisional
    evidentiary

---

## 6. Intent Confidence and Ambiguity

CAL-003 should not apply an authority policy when the user's intent cannot be determined with sufficient confidence.

Intent classification therefore includes an ambiguity check before authority selection.

The intended flow is:

    User Question
         ↓
    Intent Classification
         ↓
    Intent Confidence Evaluation
         ↓
    Is intent sufficiently clear?
         ├─ Yes → Apply authority policy
         └─ No  → Request clarification

This prevents CAL-003 from silently selecting an inappropriate authority profile when a question could reasonably map to multiple intents.

For example:

> What happened with metadata?

This question could refer to:

- the metadata architecture
- the decision to use metadata
- the validation results
- the ingestion behavior
- lessons learned from the metadata test

Those interpretations map to different query intents and therefore different authority classes.

CAL-003 should prefer clarification over an unsupported assumption when the ambiguity materially affects which authority policy should be applied.

### Confidence Behavior

A future implementation may classify intent confidence using a model such as:

    high confidence
      → apply the identified authority policy

    medium confidence
      → broaden eligible supporting authority classes where appropriate

    low confidence
      → request clarification before retrieval

The exact thresholds and classification mechanism are implementation details and are not defined by this initial model.

The architectural principle is:

> **When intent uncertainty could materially change which knowledge should be treated as authoritative, CAL should ask rather than guess.**

## 7. Primary and Supporting Authority

CAL-003 distinguishes between primary and supporting authority.

Primary authority represents the class of knowledge most directly suited to answering the query intent.

Supporting authority provides context, constraints, corroboration, or explanation.

For example:

    intent = validation_evidence

    primary:
      evidentiary

    supporting:
      normative
      descriptive

This structure allows future retrieval logic to retrieve evidence and governing context separately instead of treating all eligible sources as equally authoritative.

A future implementation may use multiple retrieval passes such as:

    Retrieve evidentiary knowledge
             +
    Retrieve governing normative context
             ↓
          Synthesize

CAL-003 does not require that behavior in the initial implementation, but the authority model is designed to support it.

---

## 8. Metadata Relationship

Document metadata describes the knowledge source.

Example:

    case_study      = CAL-003
    document_type   = validation
    authority_class = evidentiary
    status          = approved
    domain          = ai-architecture

The metadata does not itself determine how the knowledge must be used.

The authority policy interprets metadata according to query intent.

This separation allows:

- metadata to remain stable
- retrieval policy to evolve
- new document types to be introduced
- authority behavior to change without rewriting source documents
- future CAL case studies to use different authority policies where appropriate

---

## 9. Current Metadata Attributes

The initial CAL-003 authority implementation uses:

    case_study
    document_type
    authority_class
    status
    domain

These fields describe source identity, document purpose, authority semantics, lifecycle state, and subject domain.

Metadata used for authority decisions is currently configured with:

    includeForEmbedding = false

This preserves semantic embeddings as representations of document content while keeping authority information available as an independent retrieval-control dimension.

---

## 10. Conflict Resolution

CAL-003 should not treat semantic similarity alone as sufficient when retrieved sources conflict.

Initial conflict principles are:

1. Normative knowledge governs questions about mandatory requirements and standards.
2. Approved decisional knowledge governs questions about documented architectural choices.
3. Descriptive knowledge should reflect the current approved implementation.
4. Evidentiary knowledge describes what was actually observed and may demonstrate that an implementation does not satisfy normative or descriptive expectations.
5. Reflective knowledge may identify weaknesses or recommend future changes but should not silently override approved requirements or decisions.
6. Superseded or retired knowledge should not be treated as current authority.

Future versions of the model may formalize precedence and supersession rules further.

---

## 11. Retrieval Behavior

Authority-aware retrieval should preserve semantic ranking within the authority domain selected by policy.

Validated CAL-003 behavior demonstrated:

    Question
       ↓
    Authority metadata filter
       ↓
    Eligible knowledge
       ↓
    Vector similarity
       ↓
    Most semantically relevant eligible chunks

This enables CAL-003 to constrain retrieval without assigning universal numerical weights to document classes.

---

## 12. Future Policy Implementation

The current model is documented manually to ensure the architecture is understood before it is automated.

Future implementations may represent authority policy in machine-readable configuration such as:

    config/authority-policy.yaml

or:

    config/authority-policy.json

A future policy definition may describe mappings such as:

    governance:
      primary:
        - normative
      supporting:
        - decisional

    decision_rationale:
      primary:
        - decisional
      supporting:
        - normative
        - descriptive

CAL tooling may later use this policy to:

- generate metadata sidecars
- validate metadata consistency
- detect missing classifications
- validate supported authority classes
- apply retrieval filters
- test authority-policy behavior
- synchronize approved knowledge to S3

Automation should implement approved authority policy rather than independently invent knowledge authority.

---

## 13. Future Evaluation Direction

The Knowledge Authority Model is intended to support future CAL capabilities beyond question answering.

A future evaluator may:

1. inspect an architecture artifact or implementation
2. identify the evaluation intent
3. retrieve appropriate normative, decisional, and descriptive knowledge
4. compare the artifact against authoritative CAL knowledge
5. identify conflicts, violations, or unexpected design choices
6. retrieve evidentiary or reflective knowledge for additional context
7. produce a grounded evaluation with supporting sources

This creates a foundation for future CAL capabilities in which AI does not merely retrieve and explain knowledge, but evaluates engineering artifacts against structured CAL knowledge and policy.

---

## 14. Initial Model Summary

The CAL Knowledge Authority Model establishes the following separation of concerns:

    Document
       ↓
    Knowledge Classification
       ↓
    Authority Metadata

    User Question
       ↓
    Query Intent
       ↓
    Authority Policy
       ↓
    Metadata Eligibility
       ↓
    Semantic Retrieval
       ↓
    Grounded Response

The defining principle is:

> **Intent determines which authority is appropriate; authority determines which knowledge is eligible; semantic relevance determines which eligible knowledge best answers the question.**

This model provides a configurable foundation for increasingly context-aware CAL retrieval, evaluation, and future Knowledge-as-Code capabilities.