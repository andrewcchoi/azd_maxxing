#!/bin/bash

# update-links.sh - Find and replace links in markdown files
# Supports find, replace, and batch update modes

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

# Show usage
usage() {
    cat <<EOF
Usage: $0 <command> [OPTIONS]

Find and replace links in markdown files.

COMMANDS:
    find <pattern>              Search for links containing pattern
    replace <old> <new>         Replace old URL/text with new
    batch <file>                Process replacements from file

OPTIONS:
    -h, --help                  Show this help message
    -d, --directory <dir>       Directory to search (default: project root)
    -p, --preview               Show changes without modifying files
    -b, --backup                Create .bak backup before modifying

EXAMPLES:
    # Find all links containing "microsoft.com"
    $0 find "microsoft.com"

    # Replace a URL (preview mode)
    $0 replace "old-url.com" "new-url.com" --preview

    # Replace a URL (actually modify files)
    $0 replace "old-url.com" "new-url.com"

    # Replace with backup
    $0 replace "old-url.com" "new-url.com" --backup

    # Batch replace from file (one "old,new" pair per line)
    $0 batch replacements.txt

BATCH FILE FORMAT:
    Each line should contain: old_text,new_text
    Lines starting with # are comments
    Example:
        # Update domain
        old-domain.com,new-domain.com
        /old-path/,/new-path/
EOF
    exit 0
}

# Find links containing pattern
find_links() {
    local pattern="$1"
    local search_dir="$2"
    local found=0

    echo -e "${BLUE}=== Finding Links ===${NC}"
    echo "Pattern: $pattern"
    echo "Directory: $search_dir"
    echo ""

    # Find all markdown files and search for pattern
    while IFS= read -r -d '' file; do
        local line_num=0
        while IFS= read -r line; do
            line_num=$((line_num + 1))
            if [[ "$line" =~ \[([^\]]*)\]\(([^\)]+)\) ]]; then
                local link_text="${BASH_REMATCH[1]}"
                local link_url="${BASH_REMATCH[2]}"

                if [[ "$link_url" =~ $pattern ]] || [[ "$link_text" =~ $pattern ]]; then
                    echo -e "${GREEN}$file:$line_num${NC}"
                    echo "  Text: $link_text"
                    echo "  URL:  $link_url"
                    echo ""
                    found=$((found + 1))
                fi
            fi
        done < "$file"
    done < <(find "$search_dir" -name "*.md" -type f -print0)

    echo -e "${BLUE}Found $found matching link(s)${NC}"
}

# Replace links
replace_links() {
    local old_text="$1"
    local new_text="$2"
    local search_dir="$3"
    local preview="$4"
    local backup="$5"
    local modified=0
    local total_replacements=0

    echo -e "${BLUE}=== Replace Links ===${NC}"
    echo "Old: $old_text"
    echo "New: $new_text"
    echo "Directory: $search_dir"
    [[ "$preview" == "true" ]] && echo -e "${YELLOW}PREVIEW MODE (no changes will be made)${NC}"
    echo ""

    # Find all markdown files
    while IFS= read -r -d '' file; do
        local temp_file="${file}.tmp"
        local changes=0
        local line_num=0

        # Check if file contains the old text
        if ! grep -q "$old_text" "$file" 2>/dev/null; then
            continue
        fi

        echo -e "${GREEN}Processing: $file${NC}"

        # Process file line by line
        while IFS= read -r line || [[ -n "$line" ]]; do
            line_num=$((line_num + 1))
            local new_line="$line"

            # Replace in markdown links
            if [[ "$line" =~ \[([^\]]*)\]\(([^\)]+)\) ]]; then
                if [[ "$line" =~ $old_text ]]; then
                    new_line="${line//$old_text/$new_text}"
                    if [[ "$line" != "$new_line" ]]; then
                        echo "  Line $line_num:"
                        echo -e "    ${RED}- $line${NC}"
                        echo -e "    ${GREEN}+ $new_line${NC}"
                        changes=$((changes + 1))
                        total_replacements=$((total_replacements + 1))
                    fi
                fi
            fi

            echo "$new_line" >> "$temp_file"
        done < "$file"

        if [[ $changes -gt 0 ]]; then
            modified=$((modified + 1))
            if [[ "$preview" != "true" ]]; then
                # Create backup if requested
                if [[ "$backup" == "true" ]]; then
                    cp "$file" "${file}.bak"
                fi
                mv "$temp_file" "$file"
                echo "  ✓ Updated $changes line(s)"
            else
                rm "$temp_file"
                echo "  → Would update $changes line(s)"
            fi
        else
            [[ -f "$temp_file" ]] && rm "$temp_file"
        fi
        echo ""
    done < <(find "$search_dir" -name "*.md" -type f -print0)

    echo -e "${BLUE}=== Summary ===${NC}"
    echo "Files modified: $modified"
    echo "Total replacements: $total_replacements"
    if [[ "$preview" == "true" ]]; then
        echo -e "${YELLOW}No files were changed (preview mode)${NC}"
        echo "Run without --preview to apply changes"
    elif [[ "$backup" == "true" ]]; then
        echo -e "${GREEN}Backups created with .bak extension${NC}"
    fi
}

# Batch replace from file
batch_replace() {
    local batch_file="$1"
    local search_dir="$2"
    local preview="$3"
    local backup="$4"

    if [[ ! -f "$batch_file" ]]; then
        echo -e "${RED}Error: Batch file not found: $batch_file${NC}"
        exit 1
    fi

    echo -e "${BLUE}=== Batch Replace ===${NC}"
    echo "Batch file: $batch_file"
    echo "Directory: $search_dir"
    [[ "$preview" == "true" ]] && echo -e "${YELLOW}PREVIEW MODE${NC}"
    echo ""

    local line_num=0
    while IFS=, read -r old_text new_text; do
        line_num=$((line_num + 1))

        # Skip comments and empty lines
        [[ "$old_text" =~ ^#.*$ ]] && continue
        [[ -z "$old_text" ]] && continue

        # Trim whitespace
        old_text=$(echo "$old_text" | xargs)
        new_text=$(echo "$new_text" | xargs)

        echo -e "${BLUE}[$line_num] $old_text → $new_text${NC}"
        replace_links "$old_text" "$new_text" "$search_dir" "$preview" "$backup"
        echo ""
    done < "$batch_file"

    echo -e "${GREEN}Batch processing complete${NC}"
}

# Main
main() {
    if [[ $# -eq 0 ]]; then
        usage
    fi

    local command="$1"
    shift

    local search_dir="$PROJECT_ROOT"
    local preview="false"
    local backup="false"

    # Parse common options
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                usage
                ;;
            -d|--directory)
                search_dir="$2"
                shift 2
                ;;
            -p|--preview)
                preview="true"
                shift
                ;;
            -b|--backup)
                backup="true"
                shift
                ;;
            -*)
                echo "Unknown option: $1"
                usage
                ;;
            *)
                break
                ;;
        esac
    done

    case $command in
        find)
            if [[ $# -lt 1 ]]; then
                echo -e "${RED}Error: find command requires a pattern${NC}"
                echo "Usage: $0 find <pattern>"
                exit 1
            fi
            find_links "$1" "$search_dir"
            ;;
        replace)
            if [[ $# -lt 2 ]]; then
                echo -e "${RED}Error: replace command requires old and new text${NC}"
                echo "Usage: $0 replace <old> <new> [--preview] [--backup]"
                exit 1
            fi
            replace_links "$1" "$2" "$search_dir" "$preview" "$backup"
            ;;
        batch)
            if [[ $# -lt 1 ]]; then
                echo -e "${RED}Error: batch command requires a file${NC}"
                echo "Usage: $0 batch <file> [--preview] [--backup]"
                exit 1
            fi
            batch_replace "$1" "$search_dir" "$preview" "$backup"
            ;;
        *)
            echo -e "${RED}Error: Unknown command: $command${NC}"
            usage
            ;;
    esac
}

main "$@"
