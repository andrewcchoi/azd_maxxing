#!/bin/bash

# check-links.sh - Check for broken links in markdown files
# Validates external URLs, internal anchors, and relative file paths

set -euo pipefail

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
TIMEOUT=10
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Counters
TOTAL_LINKS=0
BROKEN_LINKS=0
EXTERNAL_CHECKED=0
ANCHORS_CHECKED=0
RELATIVE_CHECKED=0

# Arrays for broken links
declare -a BROKEN_EXTERNAL
declare -a BROKEN_ANCHORS
declare -a BROKEN_RELATIVE

# Show usage
usage() {
    cat <<EOF
Usage: $0 [OPTIONS]

Check for broken links in markdown files.

OPTIONS:
    -h, --help          Show this help message
    -d, --directory     Directory to check (default: project root)
    -t, --timeout       Timeout for HTTP requests in seconds (default: 10)
    --external-only     Only check external URLs
    --internal-only     Only check internal anchors and relative paths
    --skip-external     Skip external URL checking

EXAMPLES:
    $0                          # Check all links in project
    $0 -d docs                  # Check only docs/ directory
    $0 --external-only          # Only check HTTP/HTTPS links
    $0 --skip-external          # Skip HTTP checks (faster)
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

# Check if external URL is valid
check_external_url() {
    local url="$1"
    local status

    # Use curl with HEAD request
    if status=$(curl -sIL --max-time "$TIMEOUT" -w "%{http_code}" -o /dev/null "$url" 2>&1); then
        if [[ "$status" =~ ^2[0-9]{2}$ ]] || [[ "$status" =~ ^3[0-9]{2}$ ]]; then
            return 0
        fi
    fi
    return 1
}

# Cache for file headings (associative array)
declare -A FILE_HEADINGS_CACHE

# Extract all headings from a file and cache them
cache_file_headings() {
    local file="$1"
    local cache_key="$file"

    # Return if already cached
    [[ -n "${FILE_HEADINGS_CACHE[$cache_key]:-}" ]] && return 0

    # Extract and cache all headings
    local headings=""
    while IFS= read -r line; do
        if [[ "$line" =~ ^#{1,6}[[:space:]](.+)$ ]]; then
            local heading="${BASH_REMATCH[1]}"
            local slug=$(slugify "$heading")
            headings="${headings}|${slug}|"
        fi
    done < "$file"

    FILE_HEADINGS_CACHE[$cache_key]="$headings"
}

# Check if anchor exists in file
check_anchor() {
    local file="$1"
    local anchor="$2"

    # Remove leading #
    anchor="${anchor#\#}"

    # Special cases
    [[ "$anchor" == "table-of-contents" ]] && return 0
    [[ "$anchor" == "top" ]] && return 0

    # Ensure headings are cached
    cache_file_headings "$file"

    # Check if anchor is in cached headings
    [[ "${FILE_HEADINGS_CACHE[$file]}" == *"|${anchor}|"* ]] && return 0

    return 1
}

# Check if relative path exists
check_relative_path() {
    local current_file="$1"
    local rel_path="$2"

    # Remove anchor from path
    rel_path="${rel_path%%\#*}"

    # Get directory of current file
    local current_dir=$(dirname "$current_file")

    # Resolve relative path
    local full_path
    if [[ "$rel_path" == /* ]]; then
        full_path="$PROJECT_ROOT$rel_path"
    else
        full_path="$current_dir/$rel_path"
    fi

    # Normalize path
    full_path=$(realpath -m "$full_path" 2>/dev/null || echo "$full_path")

    [[ -f "$full_path" ]]
}

# Extract and check all links in a file
check_file() {
    local file="$1"
    local line_num=0

    while IFS= read -r line; do
        line_num=$((line_num + 1))

        # Extract all markdown links: [text](url)
        while [[ "$line" =~ \[([^\]]*)\]\(([^\)]+)\) ]]; do
            local link_text="${BASH_REMATCH[1]}"
            local link_url="${BASH_REMATCH[2]}"
            local full_match="${BASH_REMATCH[0]}"
            TOTAL_LINKS=$((TOTAL_LINKS + 1))

            # Categorize and check link
            if [[ "$link_url" =~ ^https?:// ]]; then
                # External URL
                [[ "$CHECK_EXTERNAL" == "true" ]] && {
                    EXTERNAL_CHECKED=$((EXTERNAL_CHECKED + 1))
                    if ! check_external_url "$link_url"; then
                        BROKEN_EXTERNAL+=("$file:$line_num: $link_url")
                        BROKEN_LINKS=$((BROKEN_LINKS + 1))
                    fi
                }
            elif [[ "$link_url" =~ ^\# ]]; then
                # Anchor link
                [[ "$CHECK_INTERNAL" == "true" ]] && {
                    ANCHORS_CHECKED=$((ANCHORS_CHECKED + 1))
                    if ! check_anchor "$file" "$link_url"; then
                        BROKEN_ANCHORS+=("$file:$line_num: $link_url")
                        BROKEN_LINKS=$((BROKEN_LINKS + 1))
                    fi
                }
            elif [[ "$link_url" =~ ^\.\.?/ ]] || [[ ! "$link_url" =~ ^[a-z]+: ]]; then
                # Relative path
                [[ "$CHECK_INTERNAL" == "true" ]] && {
                    RELATIVE_CHECKED=$((RELATIVE_CHECKED + 1))
                    if ! check_relative_path "$file" "$link_url"; then
                        BROKEN_RELATIVE+=("$file:$line_num: $link_url")
                        BROKEN_LINKS=$((BROKEN_LINKS + 1))
                    fi
                }
            fi

            # Remove matched link to find next one
            line="${line//"$full_match"/}"
        done
    done < "$file"
}

# Main
main() {
    local check_dir="$PROJECT_ROOT"
    CHECK_EXTERNAL="true"
    CHECK_INTERNAL="true"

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
            -t|--timeout)
                TIMEOUT="$2"
                shift 2
                ;;
            --external-only)
                CHECK_INTERNAL="false"
                shift
                ;;
            --internal-only)
                CHECK_EXTERNAL="false"
                shift
                ;;
            --skip-external)
                CHECK_EXTERNAL="false"
                shift
                ;;
            *)
                echo "Unknown option: $1"
                usage
                ;;
        esac
    done

    echo -e "${BLUE}=== Link Checker ===${NC}"
    echo -e "Checking directory: ${check_dir}"
    echo -e "Timeout: ${TIMEOUT}s"
    echo ""

    # Find all markdown files
    local md_files=()
    while IFS= read -r -d '' file; do
        md_files+=("$file")
    done < <(find "$check_dir" -name "*.md" -type f -print0)

    echo -e "${BLUE}Found ${#md_files[@]} markdown files${NC}"
    echo ""

    # Check each file
    for file in "${md_files[@]}"; do
        echo -ne "Checking: $(basename "$file")...\r"
        check_file "$file" 2>&1 || echo "Error checking $file"
    done
    echo -e "\033[K" # Clear line

    # Print report
    echo -e "${BLUE}=== Summary ===${NC}"
    echo "Total links found: $TOTAL_LINKS"
    echo "External URLs checked: $EXTERNAL_CHECKED"
    echo "Anchor links checked: $ANCHORS_CHECKED"
    echo "Relative paths checked: $RELATIVE_CHECKED"
    echo ""

    if [[ $BROKEN_LINKS -eq 0 ]]; then
        echo -e "${GREEN}✓ All links are valid!${NC}"
        exit 0
    else
        echo -e "${RED}✗ Found $BROKEN_LINKS broken link(s)${NC}"
        echo ""

        # Temporarily disable unbound variable check for array access
        set +u
        if [ ${#BROKEN_EXTERNAL[@]} -gt 0 ]; then
            echo -e "${RED}Broken External URLs (${#BROKEN_EXTERNAL[@]}):${NC}"
            for link in "${BROKEN_EXTERNAL[@]}"; do
                echo "  - $link"
            done
            echo ""
        fi

        if [ ${#BROKEN_ANCHORS[@]} -gt 0 ]; then
            echo -e "${YELLOW}Broken Anchor Links (${#BROKEN_ANCHORS[@]}):${NC}"
            for link in "${BROKEN_ANCHORS[@]}"; do
                echo "  - $link"
            done
            echo ""
        fi

        if [ ${#BROKEN_RELATIVE[@]} -gt 0 ]; then
            echo -e "${YELLOW}Broken Relative Paths (${#BROKEN_RELATIVE[@]}):${NC}"
            for link in "${BROKEN_RELATIVE[@]}"; do
                echo "  - $link"
            done
            echo ""
        fi
        set -u

        exit 1
    fi
}

main "$@"
