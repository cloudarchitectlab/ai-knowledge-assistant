from pathlib import Path
import json
import sys

KNOWLEDGE_ROOT = Path("knowledge")

FILE_RULES = {
    "requirements.md": ("requirement", "normative"),
    "architecture.md": ("architecture", "descriptive"),
    "decisions.md": ("decision_log", "decisional"),
    "deployment.md": ("deployment", "procedural"),
    "validation.md": ("validation", "evidentiary"),
    "lessons-learned.md": ("lessons_learned", "reflective"),
    "security-design.md": ("security_design", "descriptive"),
    "network-design.md": ("network_design", "descriptive"),
    "ai-design.md": ("ai_design", "descriptive"),
    "engineering-review.md": ("engineering_review", "reflective"),
    "README.md": ("readme", "descriptive"),
}

DOMAIN_RULES = {
    "requirements.md": "general",
    "architecture.md": "architecture",
    "decisions.md": "architecture",
    "deployment.md": "operations",
    "validation.md": "validation",
    "lessons-learned.md": "engineering",
    "security-design.md": "security",
    "network-design.md": "networking",
    "ai-design.md": "ai-architecture",
    "engineering-review.md": "engineering",
    "README.md": "general",
}


def metadata_path(document: Path) -> Path:
    return Path(f"{document}.metadata.json")


def determine_case_study(document: Path) -> str:
    parts = document.parts

    if "standards" in parts:
        return "CAL-STANDARD"

    if "templates" in parts:
        return "CAL-TEMPLATE"

    for part in parts:
        if part.startswith("CAL-"):
            return part

    raise ValueError("unable to determine case_study")


def classify(document: Path):
    parts = document.parts
    name = document.name

    if "standards" in parts:
        return "standard", "normative", "governance"

    if "templates" in parts:
        stem = name.removesuffix("-template.md")
        return "template", "structural", stem.replace("-", "_")

    if "adr" in parts:
        return "adr", "decisional", "architecture"

    if name in FILE_RULES:
        document_type, authority_class = FILE_RULES[name]
        domain = DOMAIN_RULES[name]
        return document_type, authority_class, domain

    return None


def build_metadata(case_study, document_type, authority_class, domain):
    return {
        "metadataAttributes": {
            "case_study": {
                "value": {
                    "type": "STRING",
                    "stringValue": case_study,
                },
                "includeForEmbedding": False,
            },
            "document_type": {
                "value": {
                    "type": "STRING",
                    "stringValue": document_type,
                },
                "includeForEmbedding": False,
            },
            "authority_class": {
                "value": {
                    "type": "STRING",
                    "stringValue": authority_class,
                },
                "includeForEmbedding": False,
            },
            "status": {
                "value": {
                    "type": "STRING",
                    "stringValue": "approved",
                },
                "includeForEmbedding": False,
            },
            "domain": {
                "value": {
                    "type": "STRING",
                    "stringValue": domain,
                },
                "includeForEmbedding": False,
            },
        }
    }


def main() -> int:
    documents = sorted(KNOWLEDGE_ROOT.rglob("*.md"))

    generated = 0
    skipped = 0
    unknown = []

    for document in documents:
        sidecar = metadata_path(document)

        if sidecar.exists():
            print(f"SKIP  {document}")
            skipped += 1
            continue

        classification = classify(document)

        if classification is None:
            print(f"UNKN  {document}")
            unknown.append(document)
            continue

        document_type, authority_class, domain = classification

        try:
            case_study = determine_case_study(document)
        except ValueError:
            print(f"UNKN  {document}")
            unknown.append(document)
            continue

        metadata = build_metadata(
            case_study,
            document_type,
            authority_class,
            domain,
        )

        with sidecar.open("w") as f:
            json.dump(metadata, f, indent=2)
            f.write("\n")

        print(
            f"GEN   {document} "
            f"[{document_type} / {authority_class} / {domain}]"
        )
        generated += 1

    print()
    print(f"Generated: {generated}")
    print(f"Skipped:   {skipped}")
    print(f"Unknown:   {len(unknown)}")

    if unknown:
        print()
        print("Manual classification required:")
        for document in unknown:
            print(f"  {document}")

        return 1

    return 0


if __name__ == "__main__":
    sys.exit(main())