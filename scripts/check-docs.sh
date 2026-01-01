#!/bin/bash

# check-docs.sh - Run all documentation checks
# Master script for comprehensive documentation validation

set -euo pipefail

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Counters
CHECKS_RUN=0
CHECKS_PASSED=0
CHECKS_FAILED=0

# Show usage
usage() {
    cat <<EOF
Usage: $0 [OPTIONS]

Run all documentation checks in sequence.

OPTIONS:
    -h, --help          Show this help message
    -d, --directory     Directory to check (default: project root)
    --skip-links        Skip link checking
    --skip-toc          Skip ToC sync checking
    --skip-diagrams     Skip diagram sync checking
    --full-links        Check all links including external (slower)

EXAMPLES:
    $0                      # Run all checks
    $0 --skip-links         # Skip link validation
    $0 --full-links         # Include external URL checking
    $0 -d docs              # Check only docs/ directory
EOF
    exit 0
}

# Run a check and track results
run_check() {
    local name="$1"
    shift

    echo -e "${BLUE}▶ Running: $name${NC}"
    CHECKS_RUN=$((CHECKS_RUN + 1))

    # Run command and capture exit code
    set +e
    "$@"
    local exit_code=$?
    set -e

    if [[ $exit_code -eq 0 ]]; then
        echo -e "${GREEN}✓ $name passed${NC}"
        CHECKS_PASSED=$((CHECKS_PASSED + 1))
        echo ""
    else
        echo -e "${RED}✗ $name failed${NC}"
        CHECKS_FAILED=$((CHECKS_FAILED + 1))
        echo ""
    fi
    return 0
}

# Main
main() {
    local check_dir_option=""
    local skip_links="false"
    local skip_toc="false"
    local skip_diagrams="false"
    local full_links="false"

    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                usage
                ;;
            -d|--directory)
                check_dir_option="-d $2"
                shift 2
                ;;
            --skip-links)
                skip_links="true"
                shift
                ;;
            --skip-toc)
                skip_toc="true"
                shift
                ;;
            --skip-diagrams)
                skip_diagrams="true"
                shift
                ;;
            --full-links)
                full_links="true"
                shift
                ;;
            *)
                echo "Unknown option: $1"
                usage
                ;;
        esac
    done

    echo ""
    echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║   Documentation Check Suite           ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
    echo ""

    # 1. Link check
    if [[ "$skip_links" == "false" ]]; then
        echo -e "${BLUE}▶ Running: Link validation${NC}"
        CHECKS_RUN=$((CHECKS_RUN + 1))

        if [[ "$full_links" == "true" ]]; then
            if "$SCRIPT_DIR/check-links.sh" $check_dir_option; then
                echo -e "${GREEN}✓ Link validation passed${NC}"
                CHECKS_PASSED=$((CHECKS_PASSED + 1))
            else
                echo -e "${RED}✗ Link validation failed${NC}"
                CHECKS_FAILED=$((CHECKS_FAILED + 1))
            fi
        else
            if "$SCRIPT_DIR/check-links.sh" --internal-only $check_dir_option; then
                echo -e "${GREEN}✓ Link validation passed${NC}"
                CHECKS_PASSED=$((CHECKS_PASSED + 1))
            else
                echo -e "${RED}✗ Link validation failed${NC}"
                CHECKS_FAILED=$((CHECKS_FAILED + 1))
            fi
        fi
        echo ""
    fi

    # 2. ToC sync check
    if [[ "$skip_toc" == "false" ]]; then
        run_check "ToC sync check" \
            "$SCRIPT_DIR/check-toc.sh" $check_dir_option
    fi

    # 3. Diagram sync check
    if [[ "$skip_diagrams" == "false" ]]; then
        run_check "Diagram sync check" \
            "$SCRIPT_DIR/check-diagrams.sh" $check_dir_option
    fi

    # 4. Markdown lint (optional - only if installed)
    if command -v markdownlint &> /dev/null; then
        local lint_dir=$(dirname "$SCRIPT_DIR")
        (cd "$lint_dir" && run_check "Markdown lint" \
            markdownlint '**/*.md' --config .markdownlint.json)
    else
        echo -e "${YELLOW}⊘ Markdown lint: skipped (markdownlint not installed)${NC}"
        echo "  Install: npm install -g markdownlint-cli"
        echo ""
    fi

    # Summary
    echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║   Summary                              ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
    echo ""
    echo "Checks run: $CHECKS_RUN"
    echo -e "${GREEN}Passed: $CHECKS_PASSED${NC}"
    [[ $CHECKS_FAILED -gt 0 ]] && echo -e "${RED}Failed: $CHECKS_FAILED${NC}" || echo -e "${GREEN}Failed: 0${NC}"
    echo ""

    if [[ $CHECKS_FAILED -eq 0 ]]; then
        echo -e "${GREEN}✓ All documentation checks passed!${NC}"
        echo ""
        exit 0
    else
        echo -e "${RED}✗ Some documentation checks failed${NC}"
        echo ""
        exit 1
    fi
}

main "$@"
