#!/bin/bash

# check-toc.sh - Verify Table of Contents matches actual headings
# Ensures ToC entries correspond to real headings in the document

set -euo pipefail

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Counters
TOTAL_FILES=0
FILES_WITH_ISSUES=0
TOTAL_ISSUES=0

# Show usage
usage() {
    cat <<EOF
Usage: $0 [OPTIONS]

Verify Table of Contents matches actual document headings.

OPTIONS:
    -h, --help          Show this help message
    -d, --directory     Directory to check (default: project root)
    -v, --verbose       Show details for files with no issues

EXAMPLES:
    $0                  # Check all markdown files
    $0 -d docs          # Check only docs/ directory
    $0 -v               # Verbose output
EOF
    exit 0
}

# Convert heading to anchor slug (GitHub-style)
slugify() {
    local heading="$1"
    echo "$heading" | tr '[:upper:]' '[:lower:]' | \
        sed 's/[^a-z0-9 -]//g' | \
        sed 's/ /-/g' | \
        sed 's/--*/-/g' | \
        sed 's/^-//' | \
        sed 's/-$//'
}

# Extract ToC section and its anchor links
extract_toc_links() {
    local file="$1"
    local in_toc=false
    local toc_line_start=0
    local toc_line_end=0
    declare -g -A TOC_LINKS

    local line_num=0
    while IFS= read -r line; do
        line_num=$((line_num + 1))

        # Detect ToC start
        if [[ "$line" =~ ^##[[:space:]]*Table[[:space:]]of[[:space:]]Contents ]]; then
            in_toc=true
            toc_line_start=$line_num
            continue
        fi

        # Detect ToC end (next ## heading or ----)
        if [[ "$in_toc" == "true" ]] && [[ "$line" =~ ^##[[:space:]] || "$line" =~ ^---+$ ]]; then
            toc_line_end=$line_num
            break
        fi

        # Extract anchor links in ToC
        if [[ "$in_toc" == "true" ]] && [[ "$line" =~ \[.*?\]\((#[^\)]+)\) ]]; then
            local anchor="${BASH_REMATCH[1]}"
            anchor="${anchor#\#}"  # Remove leading #
            TOC_LINKS["$anchor"]=1
        fi
    done < "$file"
}

# Extract all headings and generate slugs
extract_headings() {
    local file="$1"
    declare -g -A HEADINGS
    declare -g -A HEADING_LINES

    local line_num=0
    while IFS= read -r line; do
        line_num=$((line_num + 1))

        # Match ## headings (but not # single or ### deeper ones for main ToC)
        if [[ "$line" =~ ^##[[:space:]](.+)$ ]]; then
            local heading="${BASH_REMATCH[1]}"
            # Remove markdown formatting
            heading=$(echo "$heading" | sed 's/\*\*//g' | sed 's/__//g' | sed 's/`//g')
            local slug=$(slugify "$heading")

            # Skip special ToC-related headings
            if [[ "$slug" != "table-of-contents" ]]; then
                HEADINGS["$slug"]=1
                HEADING_LINES["$slug"]=$line_num
            fi
        fi
    done < "$file"
}

# Check a single file
check_file() {
    local file="$1"
    local verbose="$2"
    local issues=0

    # Initialize associative arrays
    declare -A TOC_LINKS
    declare -A HEADINGS
    declare -A HEADING_LINES

    # Check if file has ToC
    if ! grep -q "^## Table of Contents" "$file" 2>/dev/null; then
        [[ "$verbose" == "true" ]] && echo -e "${BLUE}$file: No ToC found (skipping)${NC}"
        return 0
    fi

    TOTAL_FILES=$((TOTAL_FILES + 1))

    # Extract ToC links and headings
    extract_toc_links "$file"
    extract_headings "$file"

    # Check for ToC links without matching headings
    local orphaned_toc=()
    for toc_link in "${!TOC_LINKS[@]}"; do
        if [[ -z "${HEADINGS[$toc_link]:-}" ]]; then
            orphaned_toc+=("$toc_link")
            issues=$((issues + 1))
        fi
    done

    # Check for headings not in ToC
    local missing_from_toc=()
    for heading_slug in "${!HEADINGS[@]}"; do
        if [[ -z "${TOC_LINKS[$heading_slug]:-}" ]]; then
            missing_from_toc+=("$heading_slug:${HEADING_LINES[$heading_slug]}")
            issues=$((issues + 1))
        fi
    done

    # Report results
    if [[ $issues -gt 0 ]]; then
        echo -e "${YELLOW}$file:${NC}"
        FILES_WITH_ISSUES=$((FILES_WITH_ISSUES + 1))
        TOTAL_ISSUES=$((TOTAL_ISSUES + issues))

        if [[ ${#orphaned_toc[@]} -gt 0 ]]; then
            echo -e "  ${RED}ToC links without matching headings:${NC}"
            for link in "${orphaned_toc[@]}"; do
                echo "    - #$link"
            done
        fi

        if [[ ${#missing_from_toc[@]} -gt 0 ]]; then
            echo -e "  ${YELLOW}Headings not in ToC:${NC}"
            for item in "${missing_from_toc[@]}"; do
                IFS=':' read -r slug line <<< "$item"
                echo "    - #$slug (line $line)"
            done
        fi
        echo ""
    else
        [[ "$verbose" == "true" ]] && echo -e "${GREEN}$file: ✓ ToC matches headings${NC}"
    fi

    return $issues
}

# Main
main() {
    local check_dir="$PROJECT_ROOT"
    local verbose="false"

    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                usage
                ;;
            -d|--directory)
                check_dir="$2"
                shift 2
                ;;
            -v|--verbose)
                verbose="true"
                shift
                ;;
            *)
                echo "Unknown option: $1"
                usage
                ;;
        esac
    done

    echo -e "${BLUE}=== ToC Sync Checker ===${NC}"
    echo -e "Checking directory: ${check_dir}"
    echo ""

    # Find all markdown files
    local md_files=()
    while IFS= read -r -d '' file; do
        md_files+=("$file")
    done < <(find "$check_dir" -name "*.md" -type f -print0)

    # Check each file
    for file in "${md_files[@]}"; do
        check_file "$file" "$verbose" || true
    done

    # Print summary
    echo -e "${BLUE}=== Summary ===${NC}"
    echo "Files with ToC: $TOTAL_FILES"
    echo "Files with issues: $FILES_WITH_ISSUES"
    echo "Total issues: $TOTAL_ISSUES"
    echo ""

    if [[ $TOTAL_ISSUES -eq 0 ]]; then
        echo -e "${GREEN}✓ All ToCs match their headings!${NC}"
        exit 0
    else
        echo -e "${RED}✗ Found ToC sync issues${NC}"
        exit 1
    fi
}

main "$@"
