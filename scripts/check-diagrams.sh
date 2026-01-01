#!/bin/bash

# check-diagrams.sh - Verify directory tree diagrams match filesystem
# Ensures ASCII tree diagrams accurately represent actual project structure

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
DIAGRAMS_FOUND=0
DIAGRAMS_WITH_ISSUES=0
TOTAL_ISSUES=0

# Show usage
usage() {
    cat <<EOF
Usage: $0 [OPTIONS]

Verify directory tree diagrams match actual filesystem.

OPTIONS:
    -h, --help          Show this help message
    -d, --directory     Directory to check (default: project root)
    -v, --verbose       Show details for diagrams with no issues

EXAMPLES:
    $0                  # Check all markdown files
    $0 -d docs          # Check only docs/ directory
    $0 -v               # Verbose output
EOF
    exit 0
}

# Parse ASCII tree to extract file/directory paths
parse_tree_diagram() {
    local file="$1"
    local start_line="$2"
    local end_line="$3"
    declare -g -A DIAGRAM_PATHS

    local current_line=$start_line
    local base_indent=-1
    local path_stack=()

    while IFS= read -r line && [[ $current_line -le $end_line ]]; do
        current_line=$((current_line + 1))

        # Skip empty lines
        [[ -z "$line" ]] && continue

        # Check if line contains tree characters
        if [[ "$line" =~ (├──|└──|│) ]]; then
            # Calculate indent level
            local indent=0
            while [[ "${line:$indent:1}" == " " || "${line:$indent:1}" == "│" || "${line:$indent:1}" == " " ]]; do
                indent=$((indent + 1))
            done

            # Set base indent from first tree line
            if [[ $base_indent -eq -1 ]]; then
                base_indent=$indent
            fi

            # Extract the path component (after tree characters)
            local path_part=""
            if [[ "$line" =~ (├──|└──)[[:space:]]*([^[:space:]#]+) ]]; then
                path_part="${BASH_REMATCH[2]}"
                # Remove trailing comment
                path_part="${path_part%%#*}"
                # Trim whitespace
                path_part=$(echo "$path_part" | xargs)
            fi

            [[ -z "$path_part" ]] && continue

            # Calculate depth based on indent
            local depth=$(( (indent - base_indent) / 4 ))
            [[ $depth -lt 0 ]] && depth=0

            # Update path stack to current depth
            if [[ $depth -lt ${#path_stack[@]} ]]; then
                path_stack=("${path_stack[@]:0:$depth}")
            fi

            # Add current component to stack
            path_stack+=("$path_part")

            # Build full path
            local full_path=$(IFS="/"; echo "${path_stack[*]}")

            # Store path
            DIAGRAM_PATHS["$full_path"]=1
        fi
    done < "$file"
}

# Find tree diagrams in code blocks
find_tree_diagrams() {
    local file="$1"
    declare -g -a DIAGRAM_RANGES

    local in_code_block=false
    local block_start=0
    local has_tree_chars=false
    local line_num=0

    while IFS= read -r line; do
        line_num=$((line_num + 1))

        # Detect code block start/end
        if [[ "$line" =~ ^\`\`\` ]]; then
            if [[ "$in_code_block" == "false" ]]; then
                in_code_block=true
                block_start=$line_num
                has_tree_chars=false
            else
                # End of code block
                if [[ "$has_tree_chars" == "true" ]]; then
                    DIAGRAM_RANGES+=("$block_start:$line_num")
                fi
                in_code_block=false
            fi
            continue
        fi

        # Check for tree characters in code block
        if [[ "$in_code_block" == "true" ]] && [[ "$line" =~ (├──|└──|│) ]]; then
            has_tree_chars=true
        fi
    done < "$file"
}

# Determine base directory for diagram
get_base_directory() {
    local file="$1"
    local diagram_content="$2"

    # Check if diagram contains common project markers
    if echo "$diagram_content" | grep -q "azd-maxxing/"; then
        echo "$PROJECT_ROOT"
    elif echo "$diagram_content" | grep -q "^docs/"; then
        echo "$PROJECT_ROOT"
    elif echo "$diagram_content" | grep -q "^scripts/"; then
        echo "$PROJECT_ROOT"
    else
        # Default to parent of file's directory
        dirname "$(dirname "$file")"
    fi
}

# Check if path exists in filesystem
check_path_exists() {
    local base_dir="$1"
    local rel_path="$2"

    # Remove trailing / for directories
    rel_path="${rel_path%/}"

    # Try as file
    [[ -f "$base_dir/$rel_path" ]] && return 0

    # Try as directory
    [[ -d "$base_dir/$rel_path" ]] && return 0

    return 1
}

# Check a single diagram
check_diagram() {
    local file="$1"
    local start_line="$2"
    local end_line="$3"
    local verbose="$4"
    local issues=0

    DIAGRAMS_FOUND=$((DIAGRAMS_FOUND + 1))

    # Parse diagram
    parse_tree_diagram "$file" "$start_line" "$end_line"

    # Skip if no paths found (disable set -u for array check)
    set +u
    if [[ ${#DIAGRAM_PATHS[@]} -eq 0 ]]; then
        set -u
        return 0
    fi
    set -u

    # Determine base directory
    local diagram_content=$(sed -n "${start_line},${end_line}p" "$file")
    local base_dir=$(get_base_directory "$file" "$diagram_content")

    # Check each path
    local missing_paths=()
    for path in "${!DIAGRAM_PATHS[@]}"; do
        if ! check_path_exists "$base_dir" "$path"; then
            missing_paths+=("$path")
            issues=$((issues + 1))
        fi
    done

    # Report results
    if [[ $issues -gt 0 ]]; then
        echo -e "${YELLOW}$file (lines $start_line-$end_line):${NC}"
        DIAGRAMS_WITH_ISSUES=$((DIAGRAMS_WITH_ISSUES + 1))
        TOTAL_ISSUES=$((TOTAL_ISSUES + issues))

        if [[ ${#missing_paths[@]} -gt 0 ]]; then
            echo -e "  ${RED}Paths in diagram that don't exist:${NC}"
            for path in "${missing_paths[@]}"; do
                echo "    - $path"
            done
        fi
        echo ""
    else
        [[ "$verbose" == "true" ]] && echo -e "${GREEN}$file (lines $start_line-$end_line): ✓ Diagram matches filesystem${NC}"
    fi

    return $issues
}

# Check file
check_file() {
    local file="$1"
    local verbose="$2"

    # Find diagrams in file
    declare -a DIAGRAM_RANGES
    find_tree_diagrams "$file"

    # Check each diagram
    for range in "${DIAGRAM_RANGES[@]}"; do
        IFS=':' read -r start end <<< "$range"
        check_diagram "$file" "$start" "$end" "$verbose" || true
    done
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

    echo -e "${BLUE}=== Diagram Sync Checker ===${NC}"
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
    echo "Diagrams found: $DIAGRAMS_FOUND"
    echo "Diagrams with issues: $DIAGRAMS_WITH_ISSUES"
    echo "Total issues: $TOTAL_ISSUES"
    echo ""

    if [[ $TOTAL_ISSUES -eq 0 ]]; then
        echo -e "${GREEN}✓ All diagrams match filesystem!${NC}"
        exit 0
    else
        echo -e "${RED}✗ Found diagram sync issues${NC}"
        exit 1
    fi
}

main "$@"
