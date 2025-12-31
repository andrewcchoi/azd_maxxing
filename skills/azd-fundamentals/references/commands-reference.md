# Azure Developer CLI Commands Reference

Complete reference of all azd commands with usage examples and descriptions.

## Command Categories

- [Authentication](#authentication)
- [Project Initialization](#project-initialization)
- [Deployment](#deployment)
- [Environment Management](#environment-management)
- [Service Management](#service-management)
- [Monitoring & Information](#monitoring--information)
- [Configuration](#configuration)
- [Troubleshooting](#troubleshooting)

---

## Authentication

### azd auth login
**Description:** Authenticate with Azure
**Usage:**
```bash
azd auth login
azd auth login --check-status  # Verify authentication
azd auth login --use-device-code  # Use device code flow
```

### azd auth logout
**Description:** Sign out of Azure
**Usage:**
```bash
azd auth logout
```

---

## Project Initialization

### azd init
**Description:** Initialize a new azd project
**Usage:**
```bash
azd init                        # Interactive setup
azd init --template <name>      # From specific template
azd init --template <url>       # From GitHub URL
azd init --list                 # List available templates
azd init --location eastus2     # Specify default location
azd init --subscription <id>    # Specify subscription
```

**Examples:**
```bash
# Start from todo template
azd init --template todo-nodejs-mongo

# Initialize existing project interactively
cd my-project && azd init

# From custom GitHub repo
azd init --template https://github.com/user/template
```

---

## Deployment

### azd up
**Description:** Provision infrastructure and deploy application (all-in-one)
**Usage:**
```bash
azd up                          # Full deployment
azd up --environment dev        # Specific environment
azd up --debug                  # Verbose output
```

**What it does:**
1. Provisions infrastructure
2. Builds application
3. Deploys application
4. Outputs endpoints

### azd provision
**Description:** Provision or update Azure infrastructure
**Usage:**
```bash
azd provision                   # Provision infrastructure
azd provision --preview         # Preview changes (dry-run)
azd provision --no-prompt       # Skip confirmations
```

**Use when:**
- Updating infrastructure code
- Adding/removing Azure resources
- Changing resource configurations

### azd deploy
**Description:** Deploy application code only
**Usage:**
```bash
azd deploy                      # Deploy all services
azd deploy <service-name>       # Deploy specific service
azd deploy --all                # Force deploy all services
azd deploy --from-package       # Deploy from package
```

**Examples:**
```bash
azd deploy                      # Deploy all services
azd deploy api                  # Deploy only 'api' service
```

### azd down
**Description:** Delete all Azure resources
**Usage:**
```bash
azd down                        # Interactive deletion
azd down --force                # Skip confirmation
azd down --purge                # Purge soft-deleted resources
```

**Warning:** This deletes everything. Use carefully!

---

## Environment Management

### azd env list
**Description:** List all environments
**Usage:**
```bash
azd env list
```

### azd env new
**Description:** Create a new environment
**Usage:**
```bash
azd env new <env-name>
azd env new dev --location eastus2
azd env new prod --subscription <id>
```

**Examples:**
```bash
azd env new dev
azd env new staging
azd env new prod
```

### azd env select
**Description:** Switch to a different environment
**Usage:**
```bash
azd env select <env-name>
```

**Example:**
```bash
azd env select prod
```

### azd env set
**Description:** Set an environment variable
**Usage:**
```bash
azd env set <KEY> <value>
azd env set <KEY> <value> --environment <env-name>
```

**Examples:**
```bash
azd env set DATABASE_NAME mydb
azd env set API_KEY secret123
azd env set AZURE_LOCATION westus2
```

### azd env get-values
**Description:** Display all environment variables
**Usage:**
```bash
azd env get-values
azd env get-values --environment dev
```

### azd env refresh
**Description:** Refresh environment state from Azure
**Usage:**
```bash
azd env refresh
azd env refresh --environment prod
```

---

## Service Management

### azd package
**Description:** Package application for deployment
**Usage:**
```bash
azd package                     # Package all services
azd package <service-name>      # Package specific service
```

### azd restore
**Description:** Restore application dependencies
**Usage:**
```bash
azd restore                     # Restore all services
azd restore <service-name>      # Restore specific service
```

---

## Monitoring & Information

### azd show
**Description:** Show deployed application information
**Usage:**
```bash
azd show                        # Show current environment
azd show --output json          # JSON format
```

**Output includes:**
- Service endpoints
- Resource names
- Deployment status

### azd monitor
**Description:** Monitor application with Application Insights
**Usage:**
```bash
azd monitor                     # Open monitoring dashboard
azd monitor --logs              # View logs
azd monitor --overview          # Overview dashboard
```

### azd version
**Description:** Show azd version
**Usage:**
```bash
azd version
```

---

## Configuration

### azd config set
**Description:** Configure azd settings
**Usage:**
```bash
azd config set <key> <value>
azd config set defaults.location eastus2
azd config set defaults.subscription <id>
```

**Common settings:**
```bash
azd config set defaults.location eastus2
azd config set defaults.subscription <subscription-id>
azd config set alpha.resourceGroupName <rg-name>
```

### azd config get
**Description:** Get configuration value
**Usage:**
```bash
azd config get <key>
azd config get defaults.location
```

### azd config list
**Description:** List all configuration
**Usage:**
```bash
azd config list
azd config list --output json
```

### azd config unset
**Description:** Remove configuration value
**Usage:**
```bash
azd config unset <key>
```

---

## Troubleshooting

### azd pipeline config
**Description:** Configure CI/CD pipeline
**Usage:**
```bash
azd pipeline config                    # Interactive setup
azd pipeline config --provider github  # GitHub Actions
azd pipeline config --provider azdo    # Azure DevOps
```

### azd template list
**Description:** List available templates
**Usage:**
```bash
azd template list
azd template list --source <url>
```

### azd template show
**Description:** Show template details
**Usage:**
```bash
azd template show <template-name>
```

---

## Global Flags

These flags work with most commands:

| Flag | Description |
|------|-------------|
| `--help`, `-h` | Show command help |
| `--cwd <path>` | Set working directory |
| `--debug` | Enable debug logging |
| `--no-prompt` | Disable interactive prompts |
| `--output <format>` | Output format: json, table, none |
| `--environment <name>` | Target specific environment |

**Examples:**
```bash
azd up --debug                          # Verbose output
azd deploy --no-prompt                  # Skip confirmations
azd show --output json                  # JSON output
azd provision --environment staging     # Target staging
```

---

## Common Command Sequences

### First-Time Deployment
```bash
azd auth login
azd init --template todo-nodejs-mongo
azd up
```

### Daily Development Workflow
```bash
# Make code changes
azd deploy              # Deploy code only

# Make infrastructure changes
cd infra && edit main.bicep
azd provision           # Update infrastructure
```

### Multi-Environment Workflow
```bash
# Create environments
azd env new dev
azd env new staging
azd env new prod

# Deploy to dev
azd env select dev
azd up

# Deploy to staging
azd env select staging
azd up

# Deploy to prod
azd env select prod
azd up
```

### Cleanup
```bash
azd down --force        # Delete all resources
```

---

## Exit Codes

| Code | Meaning |
|------|---------|
| 0 | Success |
| 1 | General error |
| 2 | Configuration error |
| 130 | User cancelled (Ctrl+C) |

---

## Environment Variables

azd respects these environment variables:

| Variable | Description |
|----------|-------------|
| `AZURE_SUBSCRIPTION_ID` | Default subscription |
| `AZURE_LOCATION` | Default Azure region |
| `AZURE_ENV_NAME` | Environment name |
| `AZURE_RESOURCE_GROUP` | Resource group name |
| `AZURE_PRINCIPAL_ID` | Service principal ID |

Set via:
```bash
azd env set AZURE_LOCATION westus2
```

---

## Tips & Tricks

**Preview changes before applying:**
```bash
azd provision --preview
```

**Deploy without building:**
```bash
azd deploy --from-package
```

**Force redeploy all services:**
```bash
azd deploy --all
```

**Check authentication status:**
```bash
azd auth login --check-status
```

**View deployment in Azure Portal:**
After `azd up`, note the resource group name and visit:
https://portal.azure.com

---

## Getting More Help

**Command-specific help:**
```bash
azd <command> --help
azd deploy --help
```

**Official documentation:**
https://learn.microsoft.com/azure/developer/azure-developer-cli/

**GitHub discussions:**
https://github.com/Azure/azure-dev/discussions

**Report issues:**
https://github.com/Azure/azure-dev/issues
