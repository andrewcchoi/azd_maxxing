# Documentation Link Validation Scripts

Bash scripts to maintain link integrity across markdown documentation.

## Scripts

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

## Common Workflows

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

**check-links.sh:**
- Internal-only: ~5-10 seconds (fast)
- With external URLs: ~5-10 minutes (223 HTTP requests)
- Timeout per URL: 10 seconds (configurable with `-t`)

**update-links.sh:**
- Find mode: ~1-2 seconds
- Replace mode: ~1-2 seconds

## Exit Codes

**check-links.sh:**
- `0` - All links valid
- `1` - Broken links found

**update-links.sh:**
- `0` - Success
- `1` - Error (invalid arguments, file not found, etc.)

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
