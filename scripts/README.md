# Documentation Maintenance Scripts

Bash scripts for comprehensive documentation validation and maintenance.

## Overview

| Script | Purpose | Speed |
|--------|---------|-------|
| `check-docs.sh` | Run all checks (master script) | Fast |
| `check-links.sh` | Validate links (external, anchor, relative) | Slow (with external) |
| `check-toc.sh` | Verify ToC matches headings | Fast |
| `check-diagrams.sh` | Verify directory trees match filesystem | Fast |
| `update-links.sh` | Find and replace links | Fast |

## Scripts

### check-docs.sh

**Master script** that runs all documentation checks in sequence.

**Usage:**

```bash
# Run all checks
./scripts/check-docs.sh

# Run with options
./scripts/check-docs.sh --skip-links     # Skip link validation
./scripts/check-docs.sh --full-links     # Include external URLs
./scripts/check-docs.sh -d docs          # Check only docs/
```

**What it runs:**
1. Link validation (internal only by default)
2. ToC sync check
3. Diagram sync check
4. Markdown lint (if installed)

**Output:**
- Individual check results
- Summary with pass/fail counts
- Exit code: 0 = all pass, 1 = failures

---

### check-links.sh

Detects broken links in markdown files. Validates:
- **External URLs** - HTTP/HTTPS links via HEAD requests
- **Anchor links** - Internal `#heading` references
- **Relative paths** - Cross-file markdown references

**Usage:**

```bash
# Check all links (takes ~5-10 min for external URLs)
./scripts/check-links.sh

# Check only internal links (fast)
./scripts/check-links.sh --internal-only

# Check only docs/ directory
./scripts/check-links.sh -d docs

# Skip external URL checking (much faster)
./scripts/check-links.sh --skip-external
```

**Output:**
- Summary report with counters
- Broken links grouped by type (external, anchor, relative)
- File:line locations for each broken link
- Exit code: 0 = all valid, 1 = broken links found

### update-links.sh

Find and replace links across all markdown files.

**Find mode:**

```bash
# Find all links containing "microsoft.com"
./scripts/update-links.sh find "microsoft.com"

# Search in specific directory
./scripts/update-links.sh find "github.com" -d docs
```

**Replace mode:**

```bash
# Preview changes (no modifications)
./scripts/update-links.sh replace "old-url" "new-url" --preview

# Replace with backup files
./scripts/update-links.sh replace "old-url" "new-url" --backup

# Replace (actual modification)
./scripts/update-links.sh replace "old-url" "new-url"
```

**Batch mode:**

Create a file with replacement pairs (one per line):

```text
# replacements.txt
old-domain.com,new-domain.com
/old-path/,/new-path/
```

Run batch replacements:

```bash
# Preview batch changes
./scripts/update-links.sh batch replacements.txt --preview

# Apply batch replacements
./scripts/update-links.sh batch replacements.txt
```

---

### check-toc.sh

Verify Table of Contents matches actual document headings.

**Usage:**

```bash
# Check all markdown files
./scripts/check-toc.sh

# Check specific directory
./scripts/check-toc.sh -d docs

# Verbose output
./scripts/check-toc.sh -v
```

**What it checks:**
- ToC links that point to non-existent headings
- Headings that exist but aren't in ToC
- Uses GitHub-style slug generation for matching

**Output:**
- Files with ToC/heading mismatches
- Specific issues with line numbers
- Exit code: 0 = all match, 1 = issues found

---

### check-diagrams.sh

Verify directory tree diagrams match actual filesystem.

**Usage:**

```bash
# Check all markdown files
./scripts/check-diagrams.sh

# Check specific directory
./scripts/check-diagrams.sh -d docs

# Verbose output
./scripts/check-diagrams.sh -v
```

**What it checks:**
- ASCII tree diagrams (with `├──`, `└──`, `│` characters)
- Paths in diagram that don't exist in filesystem
- Detects outdated diagrams after file moves/deletions

**Output:**
- Diagrams with filesystem mismatches
- Missing paths with locations
- Exit code: 0 = all match, 1 = issues found

---

## Common Workflows

### Run all checks

```bash
# Fast check (internal links only, no external HTTP)
./scripts/check-docs.sh

# Full check including external URLs (slower)
./scripts/check-docs.sh --full-links

# Check specific directory only
./scripts/check-docs.sh -d docs
```

### Check for broken links before commit

```bash
# Fast check (internal links only)
./scripts/check-links.sh --internal-only

# Full check (slower, includes HTTP requests)
./scripts/check-links.sh
```

### Update a moved documentation file

```bash
# Find all references
./scripts/update-links.sh find "old-filename.md"

# Preview replacement
./scripts/update-links.sh replace "old-filename.md" "new-filename.md" --preview

# Apply replacement
./scripts/update-links.sh replace "old-filename.md" "new-filename.md"
```

### Bulk update URLs

```bash
# Create replacements file
cat > url-updates.txt <<EOF
# Update Microsoft Learn domain paths
/en-us/azure/developer,/azure/developer
learn.microsoft.com/training,docs.microsoft.com/learn
EOF

# Apply updates with backup
./scripts/update-links.sh batch url-updates.txt --backup
```

## Performance

| Script | Speed |
|--------|-------|
| `check-docs.sh` | 10-15 seconds (internal only) |
| `check-links.sh` (internal) | 5-10 seconds |
| `check-links.sh` (with external) | 5-10 minutes (223 HTTP requests) |
| `check-toc.sh` | 2-3 seconds |
| `check-diagrams.sh` | 2-3 seconds |
| `update-links.sh` | 1-2 seconds |

**Note:** External URL checking timeout: 10 seconds (configurable with `-t`)

## Exit Codes

| Script | Exit Code 0 | Exit Code 1 |
|--------|-------------|-------------|
| `check-docs.sh` | All checks passed | Any check failed |
| `check-links.sh` | All links valid | Broken links found |
| `check-toc.sh` | All ToCs match | Mismatches found |
| `check-diagrams.sh` | All diagrams match | Mismatches found |
| `update-links.sh` | Success | Error occurred |

## Link Statistics

Current codebase (21 markdown files):
- **223 external URLs** (learn.microsoft.com, github.com, aka.ms, etc.)
- **109 anchor links** (internal document navigation)
- **7 relative links** (cross-file references)

## Implementation Details

### Anchor Slug Generation

The scripts use GitHub-style heading-to-slug conversion:
- Lowercase all characters
- Remove special characters (keep: a-z, 0-9, spaces, hyphens)
- Replace spaces with hyphens
- Remove consecutive hyphens

Example: `"Part 2: Your First Deployment"` → `"part-2-your-first-deployment"`

### External URL Checking

Uses `curl` with:
- HEAD requests (faster than GET)
- 10-second timeout
- HTTP 2xx and 3xx status codes considered valid

### File Modifications

**update-links.sh** modifies files in-place:
- Processes line by line to preserve formatting
- Creates temporary files during updates
- Optional `.bak` backup files
- Preview mode shows diff without changes

## Markdown Linting

The project includes `.markdownlint.json` configuration for consistent markdown formatting.

**Install markdownlint:**
```bash
npm install -g markdownlint-cli
```

**Run manually:**
```bash
markdownlint "**/*.md" --config .markdownlint.json
```

**Configuration highlights:**
- Line length (MD013): Disabled - docs have long lines
- Inline HTML (MD033): Allowed - needed for tables
- First line heading (MD041): Disabled - allows frontmatter
- Duplicate headings (MD024): Allowed in different sections

**Note:** `check-docs.sh` automatically runs markdownlint if installed.
