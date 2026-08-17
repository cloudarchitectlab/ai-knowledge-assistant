from pathlib import Path
import json
import sys

KNOWLEDGE_ROOT = Path("knowledge")

SUPPORTED_DOCUMENT_EXTENSIONS = {".md"}

REQUIRED_ATTRIBUTES = {
    "case_study",
    "document_type",
    "authority_class",
    "status",
    "domain",
}

VALID_AUTHORITY_CLASSES = {
    "normative",
    "decisional",
    "descriptive",
    "evidentiary",
    "procedural",
    "reflective",
    "structural",
}


def is_knowledge_document(path: Path) -> bool:
    return path.is_file() and path.suffix in SUPPORTED_DOCUMENT_EXTENSIONS


def metadata_path(document: Path) -> Path:
    return Path(f"{document}.metadata.json")


def validate_sidecar(sidecar: Path) -> list[str]:
    errors = []

    try:
        with sidecar.open() as f:
            data = json.load(f)
    except json.JSONDecodeError as exc:
        return [f"invalid JSON: {exc}"]
    except OSError as exc:
        return [f"unable to read sidecar: {exc}"]

    attributes = data.get("metadataAttributes")

    if not isinstance(attributes, dict):
        return ["missing or invalid metadataAttributes object"]

    missing_attributes = REQUIRED_ATTRIBUTES - attributes.keys()

    if missing_attributes:
        errors.append(
            "missing attributes: " + ", ".join(sorted(missing_attributes))
        )

    authority = attributes.get("authority_class", {})
    authority_value = (
        authority.get("value", {}).get("stringValue")
        if isinstance(authority, dict)
        else None
    )

    if authority_value is not None and authority_value not in VALID_AUTHORITY_CLASSES:
        errors.append(f"invalid authority_class: {authority_value}")

    for name in REQUIRED_ATTRIBUTES:
        attribute = attributes.get(name)

        if attribute is None:
            continue

        try:
            value = attribute["value"]
            value_type = value["type"]
            string_value = value["stringValue"]
            include_for_embedding = attribute["includeForEmbedding"]
        except (KeyError, TypeError):
            errors.append(f"{name}: invalid metadata structure")
            continue

        if value_type != "STRING":
            errors.append(f"{name}: expected type STRING")

        if not isinstance(string_value, str) or not string_value.strip():
            errors.append(f"{name}: empty or invalid stringValue")

        if include_for_embedding is not False:
            errors.append(f"{name}: includeForEmbedding must be false")

    return errors


def main() -> int:
    if not KNOWLEDGE_ROOT.exists():
        print(f"ERROR  Knowledge root not found: {KNOWLEDGE_ROOT}")
        return 2

    documents = sorted(
        path
        for path in KNOWLEDGE_ROOT.rglob("*")
        if is_knowledge_document(path)
    )

    missing = []
    invalid = []

    for document in documents:
        sidecar = metadata_path(document)

        if not sidecar.exists():
            print(f"MISS  {document}")
            missing.append(document)
            continue

        errors = validate_sidecar(sidecar)

        if errors:
            print(f"FAIL  {document}")
            for error in errors:
                print(f"      {error}")
            invalid.append(document)
        else:
            print(f"PASS  {document}")

    print()
    print(f"Documents checked: {len(documents)}")
    print(f"Missing metadata:  {len(missing)}")
    print(f"Invalid metadata:  {len(invalid)}")

    if missing or invalid:
        print()
        print("RESULT: FAIL")
        return 1

    print()
    print("RESULT: PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())