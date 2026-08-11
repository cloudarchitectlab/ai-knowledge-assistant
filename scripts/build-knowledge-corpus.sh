#!/bin/zsh

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DEVELOPMENT_ROOT="$(cd "$PROJECT_ROOT/.." && pwd)"

KNOWLEDGE_DIR="$PROJECT_ROOT/knowledge"

STANDARDS_SOURCE="$DEVELOPMENT_ROOT/cal-standards/standards"
TEMPLATES_SOURCE="$DEVELOPMENT_ROOT/cal/assets/templates/docs"
CAL001_SOURCE="$DEVELOPMENT_ROOT/aws-networking-foundations"
CAL002_SOURCE="$DEVELOPMENT_ROOT/enterprise-vpc-peering"
CAL003_SOURCE="$PROJECT_ROOT"

#
# Copy a documentation tree while including only Markdown files.
# Directory structure beneath the source directory is preserved.
#
copy_markdown_tree() {
  local source_dir="$1"
  local destination_dir="$2"

  if [[ ! -d "$source_dir" ]]; then
    echo "Warning: source directory not found:"
    echo "  $source_dir"
    return
  fi

  mkdir -p "$destination_dir"

  find "$source_dir" -type f -name '*.md' | while read -r file; do
    local relative_path="${file#$source_dir/}"
    local destination_path="$destination_dir/$relative_path"

    mkdir -p "$(dirname "$destination_path")"
    cp "$file" "$destination_path"
  done
}

echo "Building Cloud Architect Lab knowledge corpus..."
echo

#
# Start with a clean generated corpus.
#
rm -rf "$KNOWLEDGE_DIR"

mkdir -p \
  "$KNOWLEDGE_DIR/standards" \
  "$KNOWLEDGE_DIR/templates" \
  "$KNOWLEDGE_DIR/CAL-001" \
  "$KNOWLEDGE_DIR/CAL-002" \
  "$KNOWLEDGE_DIR/CAL-003"

#
# CAL Standards
#
find "$STANDARDS_SOURCE" \
  -maxdepth 1 \
  -type f \
  -name '*.md' \
  -exec cp {} "$KNOWLEDGE_DIR/standards/" \;

#
# CAL documentation templates
#
find "$TEMPLATES_SOURCE" \
  -maxdepth 1 \
  -type f \
  -name '*.md' \
  -exec cp {} "$KNOWLEDGE_DIR/templates/" \;

#
# CAL-001
#
if [[ -f "$CAL001_SOURCE/README.md" ]]; then
  cp "$CAL001_SOURCE/README.md" \
    "$KNOWLEDGE_DIR/CAL-001/README.md"
fi

copy_markdown_tree \
  "$CAL001_SOURCE/docs" \
  "$KNOWLEDGE_DIR/CAL-001/docs"

#
# CAL-002
#
if [[ -f "$CAL002_SOURCE/README.md" ]]; then
  cp "$CAL002_SOURCE/README.md" \
    "$KNOWLEDGE_DIR/CAL-002/README.md"
fi

copy_markdown_tree \
  "$CAL002_SOURCE/docs" \
  "$KNOWLEDGE_DIR/CAL-002/docs"

#
# CAL-003
#
if [[ -f "$CAL003_SOURCE/README.md" ]]; then
  cp "$CAL003_SOURCE/README.md" \
    "$KNOWLEDGE_DIR/CAL-003/README.md"
fi

copy_markdown_tree \
  "$CAL003_SOURCE/docs" \
  "$KNOWLEDGE_DIR/CAL-003/docs"

#
# Defensive cleanup.
#
find "$KNOWLEDGE_DIR" \
  -name '.DS_Store' \
  -delete

echo "Knowledge corpus created:"
echo "  $KNOWLEDGE_DIR"
echo

echo "Markdown documents:"
find "$KNOWLEDGE_DIR" \
  -type f \
  -name '*.md' \
  | sort

echo
echo "Total documents:"
find "$KNOWLEDGE_DIR" \
  -type f \
  -name '*.md' \
  | wc -l \
  | tr -d ' '
  