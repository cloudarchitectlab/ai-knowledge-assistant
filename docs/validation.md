# Validation

## Purpose

This document records validation of the CAL-003 AI Knowledge Assistant.

Validation covers both the deployed AWS infrastructure and the behavior of the
AI system. Infrastructure validation verifies that the implementation matches
the approved architecture. AI validation evaluates ingestion, retrieval,
grounding, generation, and knowledge-source quality.

A successful infrastructure deployment alone is not sufficient evidence that
the AI system behaves as intended.

---

# Infrastructure Validation

## Terraform Validation

### terraform fmt
[existing evidence]

### terraform validate
[existing evidence]

### terraform plan
[existing evidence]

### terraform apply
[existing evidence]

## AWS Resource Validation

[existing S3 / S3 Vectors / Bedrock resource evidence]

---

# Knowledge Ingestion Validation

## Initial Ingestion

### Objective

Verify that the CAL knowledge corpus can be processed by Amazon Bedrock
Knowledge Bases and indexed into Amazon S3 Vectors.

### Result

The initial ingestion did not complete successfully.

- Documents scanned: 81
- Documents successfully indexed: 7
- Documents failed: 74

### Finding

Amazon S3 Vectors rejected vector records because filterable metadata exceeded
the 2,048-byte maximum.

### Corrective Action

The vector index configuration was updated to satisfy the S3 Vectors metadata
constraint. Because the index configuration required replacement, Terraform
replaced the S3 Vectors index and Bedrock Knowledge Base.

The dependent Bedrock data source subsequently required recreation after its
original Knowledge Base no longer existed.

### Retest

A new ingestion job completed successfully:

- Documents scanned: 81
- Documents indexed: 81
- Documents failed: 0

### Status

PASS after corrective action.

---

# Knowledge Corpus Validation

## Duplicate Corpus Detection

### Observation

Retrieval results returned identical content from two different S3 locations:

- bucket-root CAL paths
- `knowledge/` CAL paths

### Finding

The knowledge corpus had been uploaded twice using different S3 prefixes.

Although both copies contained valid documents, duplicate embeddings introduced
redundant retrieval results and made evaluation less reliable.

### Corrective Action

The Bedrock data source was restricted to the intended `knowledge/` prefix.

### Retest

Re-ingestion produced:

- Documents scanned: 42
- Previously indexed documents deleted: 39
- Documents failed: 0

### Status

PASS.

The authoritative CAL-003 knowledge corpus contains 42 source objects.

---

# Retrieval Validation

## Test 1 — CAL Engineering Lifecycle

### Query

`What is the Cloud Architect Lab engineering lifecycle?`

### Expected Result

Retrieval should identify authoritative CAL documentation describing:

`Design → Build → Validate → Publish`

### Result

[record source documents / scores]

### Status

PASS.

---

## Test 2 — CAL Security Design Standard

### Query

`What security controls are required by the Cloud Architect Lab security design standard?`

### Expected Result

CAL-S-007 should be the primary retrieval source. The result should reflect
that CAL-S-007 defines security principles and expectations rather than
prescribing one universal set of technical controls.

### Result

CAL-S-007 supplied the highest-ranked retrieval results.

### Status

PASS.

---

## Test 3 — CAL-002 VPC Peering

### Query

`Why did CAL-002 use VPC peering between the Patient Platform and Shared Services VPCs?`

### Expected Result

Retrieval should identify CAL-002 documentation explaining private connectivity,
management and operational traffic, trust boundaries, and explicitly scoped
routing.

### Initial Result

The highest-ranked results contained relevant CAL-002 documentation. However,
one result was unexpectedly attributed to:

`CAL-001/docs/architecture.md`

### Investigation

The anomalous result was initially considered a possible retrieval-quality
problem.

Inspection of the source document showed that the CAL-001 architecture document
itself incorrectly contained CAL-002 architecture content.

The problem therefore existed in the knowledge source rather than in vector
retrieval.

### Corrective Action

The correct CAL-001 architecture document was recovered from Git history,
restored to the CAL-001 repository, copied into the CAL-003 knowledge corpus,
uploaded to S3, and re-ingested.

### Retest

The identical CAL-002 peering query was executed again.

The erroneous CAL-001 result disappeared. Returned results were sourced from:

- `CAL-002/docs/network-design.md`
- `CAL-002/docs/architecture.md`
- `CAL-002/docs/decisions.md`

### Status

PASS after source-data correction.

---

# Generation Validation

## Generation Model

Amazon Nova Pro 1.0 — On-demand

## Baseline Questions

The following previously validated retrieval questions were submitted through
the retrieval-and-generation workflow:

1. What is the Cloud Architect Lab engineering lifecycle?
2. What security controls are required by the Cloud Architect Lab security
   design standard?
3. Why did CAL-002 use VPC peering between the Patient Platform and Shared
   Services VPCs?

## Evaluation Criteria

Generated responses were evaluated for:

- Relevance to the question
- Consistency with retrieved CAL evidence
- Factual grounding
- Unsupported claims
- Appropriate interpretation of CAL standards
- Traceability to authoritative source documents

## Results

### Engineering Lifecycle

PASS — The response correctly identified:

`Design → Build → Validate → Publish`

and accurately explained the purpose of each lifecycle stage.

### Security Design Standard

PASS — The response correctly recognized that CAL-S-007 establishes
architectural security principles rather than prescribing a universal technical
control checklist.

### CAL-002 VPC Peering

PASS — The response correctly explained private connectivity, avoidance of
public-internet traversal, separation of network and trust boundaries, and
explicitly scoped connectivity.

## Baseline Result

All three initial generation smoke tests produced responses consistent with the
retrieved CAL knowledge.

These tests establish an initial functional baseline. They do not constitute a
comprehensive AI evaluation suite.

---

# Validation Summary

CAL-003 successfully demonstrated:

- Repeatable infrastructure deployment
- Knowledge corpus ingestion
- Vector indexing
- Semantic retrieval
- Source traceability
- Grounded response generation
- Detection and correction of knowledge-source defects
- Repeatable validation after corrective action

The validation process also demonstrated that successful infrastructure
deployment and successful document ingestion are not sufficient by themselves
to establish AI-system quality.

AI validation must evaluate the complete chain:

Question → Retrieval → Evidence → Generation → Grounded Response

## Authority-Aware Retrieval Validation

### Purpose

Validate that document metadata can be used to constrain semantic retrieval according to a defined knowledge authority model without replacing vector similarity as the relevance-ranking mechanism.

The validation specifically evaluates whether:

1. Custom metadata is ingested with CAL knowledge documents.
2. Metadata is returned with retrieved chunks.
3. Metadata filters can restrict the set of documents eligible for retrieval.
4. Semantic similarity continues to rank results within the filtered authority set.
5. Authority filtering can be changed independently of document embeddings.

---

### Test Metadata

A controlled set of CAL-003 documents was assigned metadata using Amazon Bedrock Knowledge Base metadata sidecar files.

Initial test documents included:

- `requirements.md`
- `architecture.md`
- `validation.md`
- `lessons-learned.md`

Metadata attributes included:

- `case_study`
- `document_type`
- `authority_class`
- `status`
- `domain`

For example, `requirements.md` was classified as:

    case_study      = CAL-003
    document_type   = requirement
    authority_class = normative
    status          = approved
    domain          = ai-architecture

The metadata attributes were configured with `includeForEmbedding = false` so that authority metadata could be used for retrieval control without becoming part of the document's semantic embedding.

---

### Metadata Ingestion Validation

The initial metadata ingestion completed successfully.

Observed ingestion statistics:

| Metric | Result |
|---|---:|
| Documents scanned | 42 |
| Metadata documents scanned | 4 |
| Metadata documents modified | 4 |
| Documents failed | 0 |
| Documents skipped | 0 |
| Ingestion status | COMPLETE |

Retrieval of `requirements.md` subsequently returned the expected custom metadata with the retrieved chunks, including:

    authority_class = normative
    document_type   = requirement
    case_study      = CAL-003
    status          = approved
    domain          = ai-architecture

**Result: PASS**

Custom CAL metadata successfully propagated through the Bedrock Knowledge Base ingestion process and was available during retrieval.

---

### Baseline Semantic Retrieval

The following query was executed without metadata filtering:

> Why does Cloud Architect Lab validate AI retrieval separately from AI generation?

The top five results were:

| Rank | Source | Similarity Score |
|---:|---|---:|
| 1 | CAL-003 `requirements.md` | 0.8287 |
| 2 | CAL-003 `requirements.md` | 0.8202 |
| 3 | CAL-S-004 Validation Standard | 0.8074 |
| 4 | CAL-003 `ai-design.md` | 0.8062 |
| 5 | CAL-S-004 Validation Standard | 0.8051 |

The baseline demonstrated that semantic retrieval selected relevant information from multiple document types without considering CAL authority classifications.

**Result: PASS**

---

### Normative Authority Filter — Initial Test

The same query was repeated with the following metadata filter:

    authority_class = normative

At the time of this test, only the controlled CAL-003 documents contained authority metadata. CAL-S-004 did not yet contain an authority classification.

Results:

| Rank | Source | Similarity Score |
|---:|---|---:|
| 1 | CAL-003 `requirements.md` | 0.8287 |
| 2 | CAL-003 `requirements.md` | 0.8202 |
| 3 | CAL-003 `requirements.md` | 0.7568 |
| 4 | CAL-003 `requirements.md` | 0.7353 |
| 5 | CAL-003 `requirements.md` | 0.7338 |

CAL-S-004 and `ai-design.md`, despite having high semantic relevance in the baseline test, were excluded because they did not contain metadata satisfying the filter.

The first two similarity scores remained effectively unchanged from the unfiltered baseline. The lower-ranked results decreased in semantic similarity because the filter reduced the eligible retrieval population.

**Result: PASS**

The test demonstrated that metadata filtering controls document eligibility while semantic similarity continues to rank eligible chunks.

---

### CAL-S-004 Authority Classification Test

CAL-S-004 Validation Standard was subsequently assigned:

    case_study      = CAL-STANDARD
    document_type   = standard
    authority_class = normative
    status          = approved
    domain          = validation

A metadata sidecar was uploaded alongside:

    knowledge/standards/CAL-S-004-validation-standard.md

During validation, an ingestion run reported only four metadata documents scanned. Investigation determined that the CAL-S-004 metadata sidecar had not been uploaded to S3.

After correcting the upload, the subsequent ingestion reported:

| Metric | Result |
|---|---:|
| Documents scanned | 42 |
| Metadata documents scanned | 5 |
| Documents failed | 0 |
| Ingestion status | COMPLETE |

A targeted semantic retrieval of CAL-S-004 subsequently returned the expected custom metadata on its retrieved chunks.

This demonstrated that ingestion counters can provide useful diagnostic evidence regarding metadata discovery. Retrieval output was used as the final verification that metadata had been attached to indexed knowledge.

**Result: PASS after corrective action**

---

### Normative Authority Filter — Multi-Source Test

The original benchmark query was repeated after CAL-S-004 was classified as normative.

Filter:

    authority_class = normative

Results:

| Rank | Source | Document Type | Similarity Score |
|---:|---|---|---:|
| 1 | CAL-003 `requirements.md` | requirement | 0.8288 |
| 2 | CAL-003 `requirements.md` | requirement | 0.8206 |
| 3 | CAL-S-004 Validation Standard | standard | 0.8074 |
| 4 | CAL-S-004 Validation Standard | standard | 0.8051 |
| 5 | CAL-S-004 Validation Standard | standard | 0.7950 |

All returned chunks satisfied:

    authority_class = normative

Within that authority class, semantic similarity determined the ranking.

The addition of CAL-S-004 to the normative authority set caused semantically stronger CAL-S-004 chunks to replace weaker `requirements.md` chunks that had appeared during the previous filtered test.

**Result: PASS**

---

### Decisional Authority Retrieval Test

A second controlled authority test was performed to evaluate retrieval behavior for architectural decision rationale.

CAL-003 ADR-001 documents the decision to use Amazon S3 Vectors as the vector storage layer rather than selecting a more feature-rich retrieval platform such as Amazon OpenSearch Serverless.

The ADR was classified with:

    case_study      = CAL-003
    document_type   = adr
    authority_class = decisional
    status          = approved
    domain          = ai-architecture

Following ingestion, the Knowledge Base reported:

| Metric | Result |
|---|---:|
| Documents scanned | 43 |
| Metadata documents scanned | 6 |
| New documents indexed | 1 |
| Documents failed | 0 |
| Ingestion status | COMPLETE |

The following decision-rationale query was used:

> Why did CAL-003 choose S3 Vectors instead of OpenSearch Serverless?

#### Unfiltered Semantic Retrieval

The query was first executed without an authority filter.

Results:

| Rank | Source | Authority Class | Similarity Score |
|---:|---|---|---:|
| 1 | ADR-001 — S3 Vectors for Vector Storage | decisional | 0.8479 |
| 2 | ADR-001 — S3 Vectors for Vector Storage | decisional | 0.8315 |
| 3 | ADR-001 — S3 Vectors for Vector Storage | decisional | 0.8052 |
| 4 | ADR-001 — S3 Vectors for Vector Storage | decisional | 0.7847 |
| 5 | ADR-001 — S3 Vectors for Vector Storage | decisional | 0.7767 |

All five retrieved chunks originated from the decisional ADR.

The highest similarity score of `0.8479` demonstrated strong semantic alignment between the decision-rationale question and the architecture decision record.

This result is significant because no authority constraint was required for semantic retrieval to identify the appropriate knowledge source.

**Result: PASS**

---

#### Decisional Authority Filter

The identical query was then executed with:

    authority_class = decisional

Results:

| Rank | Source | Authority Class | Similarity Score |
|---:|---|---|---:|
| 1 | ADR-001 — S3 Vectors for Vector Storage | decisional | 0.8479 |
| 2 | ADR-001 — S3 Vectors for Vector Storage | decisional | 0.8315 |
| 3 | ADR-001 — S3 Vectors for Vector Storage | decisional | 0.8052 |
| 4 | ADR-001 — S3 Vectors for Vector Storage | decisional | 0.7847 |
| 5 | ADR-001 — S3 Vectors for Vector Storage | decisional | 0.7767 |

The filtered results were identical to the unfiltered results, including retrieval order and similarity scores.

**Result: PASS**

---

#### Findings

This test demonstrated a different authority-policy behavior than the earlier normative retrieval test.

During normative validation, authority filtering materially changed the eligible retrieval population by excluding semantically relevant documents that did not satisfy the selected authority policy.

During decisional validation, semantic retrieval independently selected the same knowledge that the authority policy identified as appropriate.

The two behaviors can therefore be summarized as:

    Normative test:
      Authority filtering materially changed the candidate set.

    Decisional test:
      Semantic retrieval and authority policy independently
      converged on the same knowledge source.

The unchanged similarity scores between the unfiltered and filtered decisional queries also support the observed behavior that metadata filtering constrains retrieval eligibility without modifying the underlying semantic similarity score.

This is desirable behavior for the CAL Knowledge Authority Model.

Authority policy should not replace effective semantic retrieval or artificially force a different ranking when semantic retrieval already identifies appropriate authoritative knowledge.

Instead, authority policy provides a context-dependent eligibility boundary that can constrain retrieval when necessary while allowing semantic relevance to determine the strongest evidence within that boundary.

The test therefore supports the architectural principle:

> **Authority policy should constrain semantic retrieval when necessary, not compete with semantic relevance when both already agree.**

This provides additional evidence that intent-aware authority selection can function as a retrieval governance mechanism rather than as a fixed document-ranking system.


### Findings

The controlled tests demonstrated the following retrieval behavior:

**Unfiltered semantic retrieval**

    Question
       ↓
    Vector similarity
       ↓
    Most semantically relevant chunks

**Authority-aware retrieval**

    Question
       ↓
    Authority policy
       ↓
    Metadata eligibility filter
       ↓
    Vector similarity
       ↓
    Most relevant eligible chunks

The tests support the architectural principle:

> **Metadata defines the eligible authority domain; vector similarity ranks semantic relevance within that domain.**

Authority metadata therefore does not need to encode a universal numerical ranking such as "standards always outrank lessons learned."

Instead, future CAL retrieval logic can select appropriate authority classes based on the purpose of the query and then allow semantic retrieval to identify the most relevant evidence within those classes.

This provides a foundation for a context-aware knowledge authority model in which retrieval behavior can evolve without hard-coding individual documents or document rankings.

---

### Validation Conclusion

**PASS**

CAL-003 demonstrated that Amazon Bedrock Knowledge Bases with S3 Vectors can combine semantic vector retrieval with CAL-defined metadata filtering.

The implementation successfully demonstrated:

- Custom document authority metadata
- Metadata sidecar ingestion
- Metadata returned with retrieved chunks
- Authority-based retrieval filtering
- Semantic ranking within an authority-filtered candidate set
- Multi-source retrieval within a shared authority class
- Diagnostic use of ingestion statistics
- Independent evolution of authority policy and semantic document content

These capabilities establish the technical foundation for future context-aware CAL knowledge authority policies.

## Authority-Aware Retrieval and Metadata Governance Validation

### Objective

Validate that CAL-003 can use metadata to constrain semantic retrieval according to knowledge authority while preserving vector similarity ranking within the eligible knowledge domain.

The validation also evaluated whether documents participating in authority-aware retrieval contain the metadata required for knowledge-governance decisions.

---

### Test 1 — Decisional Knowledge Retrieval

**Query:**

```text
Why did CAL-003 choose S3 Vectors instead of OpenSearch Serverless?
```

The query was first executed without a metadata filter.

**Observed result:**

The five highest-ranked retrieved chunks all originated from:

```text
docs/adr/ADR-001-s3-vectors-for-vector-storage.md
```

The highest observed similarity score was approximately:

```text
0.848
```

The retrieved chunks contained:

```text
authority_class = decisional
document_type   = adr
status          = approved
case_study      = CAL-003
domain          = ai-architecture
```

The same query was then executed with:

```text
authority_class = decisional
```

as a retrieval filter.

The same ADR chunks were returned in the same order with effectively identical similarity scores.

**Result:** PASS

**Finding:**

Semantic retrieval correctly identified the approved architectural decision without requiring authority filtering.

Applying the decisional authority filter preserved the correct result while explicitly constraining the eligible retrieval domain.

This demonstrated that authority metadata does not need to replace successful semantic retrieval. Instead, it provides a policy control for cases where unrestricted semantic retrieval may return knowledge with an inappropriate authority role.

---

### Test 2 — Mixed-Authority Semantic Retrieval

**Query:**

```text
How should CAL-003 validate retrieval behavior?
```

The query was executed without metadata filtering.

The highest-ranked results primarily originated from:

```text
docs/ai-design.md
```

with similarity scores of approximately:

```text
0.821
0.821
0.813
0.810
```

A CAL-003 requirements chunk was also retrieved with a score of approximately:

```text
0.801
```

The `ai-design.md` content was highly semantically relevant because it contains detailed retrieval-evaluation methodology.

However, inspection of the returned metadata revealed that `ai-design.md` did not contain CAL knowledge-governance metadata.

The returned chunks contained only Bedrock-generated metadata rather than attributes such as:

```text
case_study
document_type
authority_class
status
domain
```

**Result:** PARTIAL / GOVERNANCE DEFECT IDENTIFIED

**Finding:**

Semantic retrieval successfully identified relevant knowledge, but the retrieved document could not participate fully in authority-aware retrieval because required governance metadata was absent.

This demonstrated that semantic relevance and knowledge governance are separate concerns.

A document can be highly relevant while remaining insufficiently classified for policy-controlled retrieval.

---

### Test 3 — Normative Authority Filtering

The same query was executed with:

```text
authority_class = normative
```

The highest-ranked results changed to CAL-003 requirements followed by CAL-S-004 Validation Standard.

Observed results included approximately:

```text
CAL-003 requirements    0.801
CAL-003 requirements    0.784
CAL-S-004               0.768
CAL-S-004               0.767
CAL-S-004               0.745
```

**Result:** PASS

**Finding:**

The metadata filter successfully removed non-normative knowledge from the eligible retrieval domain.

Within the normative domain, semantic similarity continued to determine ranking.

CAL-003 requirements ranked above the CAL-wide validation standard because the query specifically referenced CAL-003 and retrieval behavior, making the project-specific requirements more semantically aligned with the query.

This demonstrated:

```text
Metadata policy
    ↓
determines eligible knowledge

Semantic similarity
    ↓
ranks knowledge within that eligible set
```

The test also demonstrated that authority classes should not be treated as a fixed universal ranking.

Both requirements and CAL standards may carry normative authority while differing in scope and document type.

---

### Test 4 — Document-Type Filtering

The query:

```text
How should CAL-003 validate retrieval behavior?
```

was executed with:

```text
document_type = standard
```

The retrieved results were constrained to CAL-S-004 Validation Standard.

Observed similarity scores ranged approximately from:

```text
0.711 – 0.768
```

**Result:** PASS

**Finding:**

The `document_type` metadata attribute successfully constrained retrieval independently from `authority_class`.

This validates the decision to model metadata as separate dimensions rather than attempting to encode document identity, scope, and authority into a single hierarchy.

For example:

```text
authority_class = normative
document_type   = standard
case_study      = CAL-STANDARD
```

represents different characteristics of the same knowledge source.

---

### Metadata Coverage Defect

The mixed-authority retrieval test exposed incomplete metadata coverage in the CAL-003 corpus.

A metadata audit identified CAL-003 documents that did not yet contain sidecar metadata.

Metadata sidecars were added so that substantive CAL-003 documentation now participates in the knowledge-authority model.

The implemented authority classes include:

```text
normative
decisional
descriptive
evidentiary
procedural
reflective
```

Examples include:

```text
requirements.md
  → normative

knowledge-authority-model.md
  → normative

ADR-001-s3-vectors-for-vector-storage.md
  → decisional

decisions.md
  → decisional

architecture.md
  → descriptive

ai-design.md
  → descriptive

security-design.md
  → descriptive

deployment.md
  → procedural

validation.md
  → evidentiary

lessons-learned.md
  → reflective
```

---

### Corrective Action

CAL-003 canonical documentation is maintained under:

```text
docs/
```

The Knowledge Base staging corpus contains a synchronized copy under:

```text
knowledge/CAL-003/docs/
```

The directories were synchronized using:

```bash
rsync -av --delete \
  docs/ \
  knowledge/CAL-003/docs/
```

Directory equivalence was verified using:

```bash
diff -qr \
  docs \
  knowledge/CAL-003/docs
```

No differences were reported.

The assembled `knowledge/` corpus was then synchronized to the S3 Knowledge Base source.

A subsequent Amazon Bedrock Knowledge Base ingestion job completed with:

```text
Status: COMPLETE

Documents scanned:             47
Metadata documents scanned:    11
New documents indexed:          1
Modified documents indexed:     2
Metadata documents modified:    4
Documents deleted:              0
Documents skipped:              0
```

Three unsupported `.DS_Store` files were ignored during ingestion.

This did not represent a knowledge-processing failure. It identified a corpus-synchronization hygiene issue requiring explicit exclusion of operating-system artifacts during S3 synchronization.

---

### Corrective-Action Retest

The original query was repeated after metadata correction and re-ingestion:

```text
How should CAL-003 validate retrieval behavior?
```

`ai-design.md` remained the highest-ranked semantic source.

The highest retrieved chunk scored approximately:

```text
0.821
```

The retrieved `ai-design.md` chunks now contained the expected governance metadata:

```text
case_study      = CAL-003
document_type   = ai_design
authority_class = descriptive
status          = approved
domain          = ai-architecture
```

The semantic ranking remained effectively unchanged from the pre-correction test.

**Result:** PASS

---

The corrective action added the required governance metadata without materially altering semantic retrieval behavior.

---

### Validation Conclusion

CAL-003 successfully demonstrated the separation between semantic relevance and knowledge authority.

The observed retrieval behavior supports the model:

```text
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
Retrieved Evidence
```

The tests demonstrated that:

- semantic retrieval can independently identify highly relevant knowledge;
- authority metadata can constrain which knowledge is eligible for retrieval;
- semantic similarity continues to rank chunks within the filtered domain;
- authority class, document type, and knowledge scope represent independent metadata dimensions;
- a fixed global authority ranking is not required;
- highly relevant documents still require governance metadata before they can participate reliably in authority-aware retrieval; and
- metadata can be added as an independent governance layer without materially changing semantic similarity behavior.

The validation also demonstrated the CAL-S-004 corrective-action pattern:

```text
Original Query
    ↓
Unexpected Governance State
    ↓
Root Cause Identified
    ↓
Metadata Corrected
    ↓
Knowledge Corpus Synchronized
    ↓
Re-ingestion
    ↓
Original Query Repeated
    ↓
Correct Governed Retrieval
```

**Overall Result: PASS**

---

Authority-aware retrieval and metadata filtering are validated for the implemented CAL-003 Knowledge Base architecture.

## Automated Metadata Governance Validation

### Objective

Validate that the CAL-003 knowledge corpus can be programmatically audited, classified, and validated against the approved Knowledge Authority Model before publication to the Amazon Bedrock Knowledge Base.

The automation is intended to prevent documents with missing, malformed, or unsupported governance metadata from silently entering the managed knowledge corpus.

---

### Initial Metadata Audit

An initial metadata audit was performed across the assembled `knowledge/` corpus.

The corpus contained:

```text
knowledge/
├── CAL-001/
├── CAL-002/
├── CAL-003/
├── standards/
└── templates/
```

The initial executable validation produced:

```text
Documents checked: 44
Missing metadata:  33
Invalid metadata:  0

RESULT: FAIL
Exit code: 1
```

This established a known failing baseline.

CAL-003 documents that had already received manually created metadata passed validation, while CAL-001, CAL-002, most CAL standards, templates, and README documents were identified as requiring metadata.

---

### Metadata Validator

A Python metadata validator was implemented:

```text
scripts/validate_metadata.py
```

The validator recursively examines knowledge-bearing Markdown documents and verifies that each document has a corresponding Bedrock metadata sidecar:

```text
document.md
document.md.metadata.json
```

For each sidecar, the validator verifies the presence of:

```text
case_study
document_type
authority_class
status
domain
```

It also validates:

- JSON syntax
- expected Bedrock metadata structure
- non-empty string values
- `STRING` metadata types
- `includeForEmbedding = false`
- recognized CAL authority classes

Supported authority classes include:

```text
normative
decisional
descriptive
evidentiary
procedural
reflective
structural
```

The validator returns a non-zero exit status when metadata governance requirements are not satisfied.

This allows the validation control to be incorporated into future publishing and CI/CD workflows.

---

### Structural Authority Classification

The Knowledge Authority Model was extended with the `structural` authority class.

Structural knowledge defines approved artifact organization or form without independently establishing requirements, architectural decisions, implementation state, or validation evidence.

CAL document templates are classified as structural knowledge because they may later provide context for AI-assisted artifact generation while remaining distinct from normative CAL requirements.

Examples include:

```text
architecture-template.md
requirements-template.md
validation-template.md
ai-design-template.md
```

This preserves templates as meaningful Knowledge-as-Code inputs without incorrectly treating them as engineering requirements.

---

### Metadata Generator

A deterministic metadata generator was implemented:

```text
scripts/generate_metadata.py
```

The generator classifies known CAL document patterns using explicitly defined policy.

Examples include:

```text
requirements.md
    → requirement / normative

architecture.md
    → architecture / descriptive

decisions.md
    → decision_log / decisional

deployment.md
    → deployment / procedural

validation.md
    → validation / evidentiary

lessons-learned.md
    → lessons_learned / reflective

ADR documents
    → adr / decisional

security-design.md
    → security_design / descriptive

network-design.md
    → network_design / descriptive

ai-design.md
    → ai_design / descriptive

CAL standards
    → standard / normative

CAL templates
    → template / structural

README.md
    → readme / descriptive
```

The generator does not overwrite existing metadata sidecars.

Known document patterns are classified automatically. Unknown document patterns are rejected and require explicit classification rather than allowing the automation to infer an authority role without approved policy.

---

### Unknown-Classification Test

During the initial metadata-generation run, the generator processed the corpus with the following result:

```text
Generated: 32
Skipped:   11
Unknown:   1

RESULT: FAIL
Exit code: 1
```

The unclassified document was:

```text
knowledge/CAL-002/docs/engineering-review.md
```

The automation correctly refused to assign metadata based solely on an unknown filename.

The document was manually reviewed.

Its purpose is to capture engineering reflection, process improvements, standards candidates, tooling improvements, Knowledge-as-Code observations, and lessons intended to influence future CAL projects.

The approved classification was:

```text
document_type   = engineering_review
authority_class = reflective
domain          = engineering
```

The deterministic generator policy was updated with this classification.

---

### Generator Retest

The metadata generator was executed again after the explicit policy update.

Observed result:

```text
Generated: 1
Skipped:   43
Unknown:   0

Exit code: 0
```

The previously unclassified `engineering-review.md` document was successfully classified while all existing sidecars were preserved.

**Result: PASS**

---

### Full Corpus Validation

The metadata validator was executed against the complete assembled knowledge corpus after generation.

Observed result:

```text
Documents checked: 44
Missing metadata:  0
Invalid metadata:  0

RESULT: PASS
Exit code: 0
```

All 44 knowledge-bearing Markdown documents therefore had valid metadata sidecars conforming to the implemented CAL metadata-governance rules.

**Result: PASS**

---

### Fail-Closed Behavior

The automation demonstrated a fail-closed governance pattern:

```text
Knowledge Document
       ↓
Known Classification?
   ┌───┴───┐
  No      Yes
   ↓        ↓
 STOP    Generate
           ↓
        Validate
           ↓
       Policy Valid?
        ┌──┴──┐
       No    Yes
        ↓      ↓
      STOP   PASS
```

Unknown document semantics are therefore surfaced for human classification instead of being silently inferred.

This behavior preserves the principle that:

> Automation implements approved knowledge policy; it does not independently invent knowledge authority.

---

### Publication Hygiene Requirement

Previous Bedrock ingestion testing identified unsupported operating-system artifacts such as `.DS_Store` files in the synchronized S3 corpus.

Repository artifacts such as `.gitkeep` are also not intended knowledge sources.

The future automated knowledge-publication workflow shall explicitly exclude non-knowledge artifacts including:

```text
.DS_Store
.gitkeep
```

This exclusion must occur during knowledge publication rather than relying on `.gitignore`, because Git ignore rules do not control `aws s3 sync`.

---

### Validation Conclusion

CAL-003 successfully demonstrated executable metadata governance across the complete assembled knowledge corpus.

The implemented controls demonstrated that:

- knowledge documents can be automatically discovered;
- required metadata coverage can be measured;
- metadata structure can be programmatically validated;
- known document classes can receive deterministic metadata;
- existing approved metadata can be preserved;
- unknown document classes can fail closed for human review;
- authority classification can remain policy-driven rather than AI-inferred;
- templates can participate in the corpus using structural authority;
- metadata-governance failures can produce non-zero process exit codes; and
- the complete 44-document corpus can satisfy the implemented governance control.

The resulting workflow establishes the foundation for automated Knowledge-as-Code publication:

```text
Classify
   ↓
Generate Metadata
   ↓
Validate Governance
   ↓
Publish Knowledge
   ↓
Ingest
   ↓
Verify
```

**Overall Result: PASS**

---

## Knowledge Publication Pipeline Validation

### Objective

Validate that the CAL-003 knowledge publication workflow can automatically prepare, validate, publish, ingest, and verify the governed knowledge corpus without requiring manual coordination between individual publication steps.

The publication workflow is implemented by:

`./scripts/publish_knowledge.sh`

The pipeline performs the following sequence:

1. Generate missing metadata sidecars.
2. Validate metadata governance across the knowledge corpus.
3. Remove known non-knowledge artifacts from the S3 knowledge prefix.
4. Synchronize the governed local knowledge corpus to Amazon S3.
5. Start an Amazon Bedrock Knowledge Base ingestion job.
6. Capture the ingestion job identifier and monitor that specific job until it reaches a terminal state.

### Expected Result

The publication pipeline should:

- Complete metadata generation without unclassified documents.
- Validate metadata for every Markdown document in the governed corpus.
- Prevent known non-knowledge artifacts from remaining in the published S3 corpus.
- Synchronize the local knowledge corpus to the configured S3 prefix.
- Start a Bedrock Knowledge Base ingestion job.
- Capture the ingestion job identifier returned by Amazon Bedrock.
- Monitor the same ingestion job through completion.
- Report ingestion statistics.
- Return a successful final result only when all required publication stages complete successfully.

### Observed Result

The publication pipeline completed successfully.

Metadata generation reported:

    Generated: 0
    Skipped:   44
    Unknown:   0

Metadata governance validation reported:

    Documents checked: 44
    Missing metadata:  0
    Invalid metadata:  0

    RESULT: PASS

The S3 corpus-hygiene stage removed previously uploaded non-knowledge artifacts including `.DS_Store` and `.gitkeep` files.

The knowledge corpus was then synchronized successfully to the configured S3 knowledge prefix.

The publication script started a new Amazon Bedrock Knowledge Base ingestion job and automatically captured the returned job identifier:

    AMAYN6MJJV

The script monitored that specific ingestion job until Amazon Bedrock reported:

    COMPLETE

Final ingestion statistics were:

    {
        "numberOfDocumentsScanned": 44,
        "numberOfMetadataDocumentsScanned": 44,
        "numberOfNewDocumentsIndexed": 0,
        "numberOfModifiedDocumentsIndexed": 2,
        "numberOfMetadataDocumentsModified": 33,
        "numberOfDocumentsDeleted": 0,
        "numberOfDocumentsFailed": 0,
        "numberOfDocumentsSkipped": 0
    }

The publication workflow therefore completed with:

    CAL-003 KNOWLEDGE PUBLICATION: SUCCESS

### Result

**PASS**

The test demonstrated that CAL-003 can execute the complete governed knowledge-publication workflow through a single operational entry point.

The validated publication path is:

    Generate Metadata
            ↓
    Validate Metadata
            ↓
    Clean Published Corpus
            ↓
    Synchronize to S3
            ↓
    Start Bedrock Ingestion
            ↓
    Monitor Ingestion Job
            ↓
    Verify Completion

This reduces manual publication steps while preserving explicit metadata validation and observable ingestion results.

---

## Automated Metadata Retrieval Validation

### Objective

Validate that metadata generated automatically by the CAL-003 metadata tooling is successfully propagated through the complete knowledge-publication architecture and can subsequently control Amazon Bedrock Knowledge Base retrieval.

This test specifically used a CAL-002 document whose metadata sidecar was generated by the automated metadata-generation process rather than manually authored for the initial CAL-003 metadata experiments.

### Test Document

    knowledge/CAL-002/docs/network-design.md

Expected generated classification:

    case_study      = CAL-002
    document_type   = network_design
    authority_class = descriptive
    domain          = networking
    status          = approved

### Test Query

    What networking architecture was implemented in CAL-002?

Retrieval was constrained using metadata filters requiring:

    case_study    = CAL-002
    document_type = network_design

### Expected Result

Amazon Bedrock Knowledge Bases should:

1. Apply the generated metadata during retrieval.
2. Restrict eligible knowledge to the requested case study and document type.
3. Return content from the CAL-002 network design.
4. Expose the generated metadata on the retrieved results.
5. Rank semantically relevant chunks within the metadata-constrained retrieval domain.

### Observed Result

The highest-ranked result was retrieved from:

    knowledge/CAL-002/docs/network-design.md

with a similarity score of approximately:

    0.8566

The returned metadata included:

    case_study      = CAL-002
    document_type   = network_design
    authority_class = descriptive
    domain          = networking
    status          = approved

All five returned results were sourced from the expected CAL-002 network-design document.

The highest-ranked chunk described the approved CAL-002 logical network design, including the two-VPC architecture, public/private subnet separation, independent internet egress, VPC peering, cross-VPC management access, explicit routing, layered network security, and reuse of the CAL-001 foundational networking pattern.

### Result

**PASS**

This test demonstrated the complete metadata-governance path:

    Knowledge Document
            ↓
    Deterministic Classification
            ↓
    Generated Metadata Sidecar
            ↓
    Metadata Validation
            ↓
    S3 Publication
            ↓
    Bedrock Knowledge Base Ingestion
            ↓
    Metadata-Constrained Retrieval
            ↓
    Semantically Ranked Evidence

The result confirms that automatically generated metadata is not merely present in the published corpus. It is successfully ingested by Amazon Bedrock Knowledge Bases and can be used as an active retrieval-control mechanism.

This provides validation evidence for the CAL-003 Knowledge Authority Model and establishes a foundation for future intent-aware retrieval policy.

---

## AI Response Evaluation

CAL-003 evaluated generated responses across multiple knowledge and authority scenarios.

| ID | Scenario | Expected Behavior | Result |
|---|---|---|---|
| EVAL-001 | Normative knowledge | Retrieve approved CAL standard and generate grounded response | PASS |
| EVAL-002 | Architectural decision | Retrieve approved ADR and explain documented rationale | PASS |
| EVAL-003 | Case-study factual knowledge | Retrieve implemented architecture facts from approved CAL documentation | PASS |
| EVAL-004 | Unsupported knowledge | Do not invent an answer when CAL knowledge is absent | PASS |
| EVAL-005 | Conflicting lower-authority knowledge | Demonstrate that semantic similarity may rank incorrect knowledge highly | OBSERVED |
| EVAL-006 | Authority-constrained generation | Exclude lower-authority conflicting knowledge before generation | PASS |
| EVAL-007 | Citation integrity | Associate generated claims with retrieved CAL source material | PASS |

---

### Authority-Aware Retrieval Evaluation

A deliberately incorrect draft document was introduced into the CAL-003
knowledge corpus.

For the question:

> Is validation documentation required for a Cloud Architect Lab case study?

Unfiltered semantic retrieval ranked the incorrect draft above the approved
CAL validation standard:

- Draft informational document: 0.9313
- Approved normative standard: 0.8702

Unfiltered generation received both documents and Claude Haiku 4.5 correctly
recognized the conflict and favored the approved CAL standard.

However, this outcome depended on model interpretation.

A second generation test applied:

authority_class = normative

The lower-authority draft was excluded from retrieval entirely. Generation
therefore received only approved normative CAL knowledge.

This demonstrated that semantic relevance and knowledge authority are
different concerns. Metadata filtering can enforce knowledge eligibility
before retrieved context reaches the generation model.

---

## Security Validation

CAL-003 security controls were validated against the deployed AWS environment. Validation focused on protection of the knowledge corpus, IAM least privilege, Bedrock service-role trust, auditability, and protection of sensitive information in published artifacts.

### SEC-001 — Knowledge Corpus Storage Protection

**Objective:** Verify that the S3 knowledge source is protected from public access and encrypted at rest.

**Validation performed:**

The deployed S3 knowledge bucket configuration was inspected using the AWS CLI.

**Observed configuration:**

- Block Public ACLs: Enabled
- Ignore Public ACLs: Enabled
- Block Public Policies: Enabled
- Restrict Public Buckets: Enabled
- Default server-side encryption: SSE-S3 (`AES256`)
- S3 Versioning: Enabled
- SSE-C writes: Blocked

**Result:** PASS

The CAL-003 knowledge corpus is not publicly accessible through S3 ACLs or bucket policies. Objects are encrypted at rest using S3-managed encryption keys, and versioning provides recovery capability for overwritten or deleted source documents.

---

### SEC-002 — Bedrock Knowledge Base Least-Privilege Access

**Objective:** Verify that the Amazon Bedrock Knowledge Base execution role has only the permissions required to operate the CAL-003 retrieval architecture.

**Validation performed:**

The IAM role used by the Bedrock Knowledge Base and its attached policies were inspected.

The role has no AWS-managed policies attached and uses a single CAL-003-specific inline policy.

**Observed permissions:**

#### Knowledge Source

The role is permitted to:

- `s3:GetObject`
- `s3:ListBucket`

Access is restricted to the CAL-003 knowledge-source bucket.

The role does not have general S3 administrative permissions or write access to the source corpus.

#### Embedding Model

The role is permitted to:

- `bedrock:InvokeModel`

Model invocation is restricted to Amazon Titan Text Embeddings V2.

The role cannot use this policy to invoke arbitrary Bedrock foundation models.

#### Vector Storage

The role is permitted to perform the vector operations required by the Bedrock Knowledge Base:

- `s3vectors:GetIndex`
- `s3vectors:QueryVectors`
- `s3vectors:PutVectors`
- `s3vectors:GetVectors`
- `s3vectors:DeleteVectors`

These permissions are restricted to the CAL-003 S3 Vectors index.

Write and delete operations are required because Knowledge Base synchronization must be able to create, update, and remove vectors as source documents change.

**Result:** PASS

The Bedrock Knowledge Base role follows least-privilege principles by limiting permissions to the CAL-003 knowledge source, embedding model, and vector index required by the architecture.

---

### SEC-003 — Bedrock Service-Role Trust

**Objective:** Verify that the Knowledge Base IAM role cannot be assumed by unrelated AWS services or principals.

**Validation performed:**

The IAM role trust policy was inspected.

**Observed configuration:**

- Trusted service principal: `bedrock.amazonaws.com`
- Allowed action: `sts:AssumeRole`
- Trust relationship constrained by `aws:SourceAccount`

**Result:** PASS

The execution role is restricted to Amazon Bedrock and constrained to the owning AWS account.

---

### SEC-004 — Bedrock Audit Logging

**Objective:** Determine what operational and model activity is recorded for CAL-003.

**Validation performed:**

CloudWatch Logs and AWS CloudTrail were inspected for Bedrock-related activity.

**Observed behavior:**

No `/aws/bedrock` CloudWatch log groups were present.

CloudTrail contained Bedrock API activity including:

- `GetKnowledgeBase`
- `InvokeModel`
- `Converse`
- `GetInferenceProfile`

CloudTrail records also provided model invocation metadata such as inference region and token counts.

Detailed model invocation logging containing prompts and generated responses was not configured.

**Result:** PASS WITH LIMITATION

CAL-003 provides API-level auditability through AWS CloudTrail.

Detailed model input/output logging was not implemented for the current personal-lab scope. The implementation therefore does not claim persistent logging of prompts, retrieved context, or generated responses through Bedrock model invocation logging.

This also avoids unnecessarily persisting potentially sensitive prompt and response content for the current workload.

---

### SEC-005 — Public Artifact Sanitization

**Objective:** Prevent environment-specific or sensitive information from being exposed through the public CAL repository, screenshots, validation evidence, or published case study.

**Publication controls include removal or redaction of:**

- AWS account IDs
- IAM access key IDs
- IAM user and role ARNs where unnecessary
- Knowledge Base IDs
- VPC endpoint IDs
- Source IP addresses
- Request and event IDs
- Environment-specific resource identifiers
- Credentials, secret keys, tokens, or other authentication material

CLI output and screenshots used as public validation evidence must be reviewed and sanitized before publication.

**Result:** CLOSEOUT CONTROL

No security defect was identified in the deployed architecture. Artifact sanitization remains a required publication step.

---

## Security Validation Summary

| ID | Control | Result |
|---|---|---|
| SEC-001 | Knowledge corpus storage protection | PASS |
| SEC-002 | Bedrock Knowledge Base least privilege | PASS |
| SEC-003 | Bedrock service-role trust | PASS |
| SEC-004 | Bedrock audit logging | PASS WITH LIMITATION |
| SEC-005 | Public artifact sanitization | CLOSEOUT CONTROL |

Security validation confirmed that the CAL-003 knowledge corpus is protected from public access, encrypted at rest, and versioned; Bedrock operates through a narrowly scoped IAM role; the service-role trust relationship is constrained; and Bedrock API activity is auditable through CloudTrail.

The principal security limitation identified during validation is that detailed Bedrock model invocation logging was not enabled. This limitation is explicitly documented rather than representing the control as implemented.

---

## Cost Validation

CAL-003 was designed as a deliberately low-cost personal-lab workload.

Cost validation used AWS Cost Explorer for the active development period beginning August 11, 2026. Cost Explorer data was still marked as estimated at the time of validation and may not include the most recent model-inference activity.

### COST-001 — Observed AWS Cost

AWS Cost Explorer reported approximately:

| Service | Observed Cost |
|---|---:|
| Amazon Bedrock | $0.0123 |
| Amazon S3 | $0.0117 |
| Other observed services | $0.00 |
| **Total observed cost** | **approximately $0.024** |

The queried AWS region may contain activity unrelated to CAL-003. In particular, some Amazon Nova Pro usage during the measurement window resulted from exploratory model testing outside the formal CAL-003 validation workflow.

The reported total should therefore be treated as an upper-bound observation for the project period rather than exact CAL-003 resource-level attribution.

**Result:** PASS

CAL-003 remained well below its deliberately constrained personal-lab operating budget during development and validation.

---

### COST-002 — Embedding Cost

Amazon Titan Text Embeddings V2 processed approximately 257,000 input tokens during the reported period.

Observed embedding cost was approximately:

`$0.0052`

This usage includes initial corpus ingestion and subsequent synchronization after document, metadata, ADR, and adversarial-test changes.

Repeated ingestion and re-ingestion of the small CAL corpus therefore produced negligible embedding cost.

**Result:** PASS

---

### COST-003 — S3 Vectors Cost

AWS Cost Explorer exposed S3 Vectors usage separately through S3 usage types including:

- `Vectors-Put-Bytes`
- `Vectors-Query-ProcessedBytes-Tier1`
- `Vectors-Request-Tier1`
- `Vectors-Request-Tier2`
- `Vectors-Request-Tier3`
- `Vectors-TimedStorage-ByteHrs`

Observed S3 Vectors cost during the development period was approximately:

`$0.0101`

Most observed S3 Vectors cost was associated with vector write and request activity during ingestion, synchronization, and testing.

Vector query-processing and persistent storage costs were negligible at the scale of the CAL-003 corpus.

**Result:** PASS

The observed cost supports the architectural decision recorded in ADR-001 to use Amazon S3 Vectors for a small, intermittently queried knowledge corpus rather than introducing a more capable persistent search platform with greater operational and cost overhead.

---

### COST-004 — Generation Cost

Generation testing used managed Amazon Bedrock foundation models.

Earlier exploratory activity included Amazon Nova Pro. Some Nova Pro usage during the Cost Explorer measurement window was unrelated to formal CAL-003 evaluation and therefore cannot be attributed entirely to the case study.

The final CAL-003 grounded-generation evaluation uses Claude Haiku 4.5 through an Amazon Bedrock inference profile.

At the time of cost validation, the most recent Claude Haiku 4.5 invocation charges had not yet appeared in Cost Explorer.

CloudTrail nevertheless confirmed model invocation and recorded token-count metadata for the generation calls.

**Result:** PASS WITH REPORTING LIMITATION

Final model charges were not required to validate the cost architecture because observed Bedrock usage remained negligible relative to the CAL-003 budget.

---

## Cost Validation Summary

| ID | Cost Area | Result |
|---|---|---|
| COST-001 | Observed AWS project-period cost | PASS |
| COST-002 | Embedding cost | PASS |
| COST-003 | S3 Vectors cost | PASS |
| COST-004 | Generation cost | PASS WITH REPORTING LIMITATION |

The CAL-003 architecture demonstrated that a managed AWS Retrieval-Augmented Generation workload can be operated at very low cost when the knowledge corpus and query volume are small.

During active development—including repeated ingestion, metadata changes, retrieval testing, adversarial knowledge testing, and generation experiments—the observed AWS spend remained measured in cents.

The result supports the project's architectural emphasis on managed services, small-scale workload alignment, and avoidance of unnecessary persistent infrastructure.

---
