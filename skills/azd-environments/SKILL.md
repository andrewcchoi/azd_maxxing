---
name: azd-environments
description: This skill should be used when the user asks about "azd env", "environment variables", "multiple environments", "dev vs prod", "environment management", "azd env set", or discusses managing different deployment environments (dev, staging, production).
version: 1.0.0
---

# Azure Developer CLI Environment Management

## Overview

This skill provides guidance on managing azd environments, environment variables, and multi-environment workflows (dev, staging, production).

## When This Skill Applies

- Managing multiple environments (dev, staging, prod)
- Setting or viewing environment variables
- Understanding `.azure/` directory
- Environment-specific configuration
- Switching between environments
- Environment variable inheritance

## What Are azd Environments?

**Environments** in azd represent separate deployments of your application with their own:
- Azure resources (separate resource groups)
- Configuration variables
- State and history
- Service endpoints

Common environment names:
- `dev` - Development/testing
- `staging` - Pre-production
- `prod` - Production
- `test` - Automated testing

## Environment Management Commands

### Create Environment
```bash
azd env new <env-name>
azd env new dev
azd env new staging --location westus2
azd env new prod --subscription <subscription-id>
```

### List Environments
```bash
azd env list
```

Output shows:
- Environment names
- Currently selected (marked with *)
- Default subscription and location

### Select Environment
```bash
azd env select <env-name>
azd env select prod
```

All subsequent azd commands operate on the selected environment.

### Delete Environment
```bash
# First, tear down Azure resources
azd down

# Then remove environment configuration
rm -rf .azure/<env-name>
```

## Environment Variables

### Setting Variables

**Individual variables:**
```bash
azd env set <KEY> <value>
azd env set DATABASE_NAME mydb
azd env set API_KEY secret123
```

**For specific environment:**
```bash
azd env set KEY value --environment staging
```

### Viewing Variables

**All variables:**
```bash
azd env get-values
```

**Specific variable:**
```bash
azd env get-values | grep KEY
```

**As JSON:**
```bash
azd env get-values --output json
```

### Removing Variables

Variables are stored in `.azure/<env>/.env`. Edit that file or:
```bash
azd env set KEY ""  # Set to empty string
```

## Built-in Environment Variables

azd automatically provides these variables:

| Variable | Description | Example |
|----------|-------------|---------|
| `AZURE_ENV_NAME` | Environment name | dev |
| `AZURE_LOCATION` | Azure region | eastus2 |
| `AZURE_SUBSCRIPTION_ID` | Subscription ID | abc-123-def |
| `AZURE_RESOURCE_GROUP` | Resource group name | rg-dev-xyz |
| `AZURE_PRINCIPAL_ID` | Service principal | (if using service principal) |

### Setting Built-in Variables

```bash
azd env set AZURE_LOCATION westus2
azd env set AZURE_SUBSCRIPTION_ID <subscription-id>
```

## Infrastructure Outputs as Variables

When infrastructure is provisioned, Bicep/Terraform outputs become environment variables.

**Bicep example:**
```bicep
output API_ENDPOINT string = 'https://${api.properties.defaultHostName}'
output DATABASE_CONNECTION_STRING string = dbConnectionString
```

**Accessing in application:**
```javascript
// Node.js example
const apiEndpoint = process.env.API_ENDPOINT;
const dbConnection = process.env.DATABASE_CONNECTION_STRING;
```

**Viewing outputs:**
```bash
azd env get-values
# Shows both set variables and infrastructure outputs
```

## Multi-Environment Workflows

### Typical Setup

**1. Create environments:**
```bash
azd env new dev
azd env new staging
azd env new prod
```

**2. Configure environment-specific variables:**
```bash
# Dev environment
azd env select dev
azd env set AZURE_LOCATION eastus2
azd env set LOG_LEVEL debug

# Production environment
azd env select prod
azd env set AZURE_LOCATION westus2
azd env set LOG_LEVEL error
```

**3. Deploy to each environment:**
```bash
azd env select dev
azd up

azd env select staging
azd up

azd env select prod
azd up
```

### Environment-Specific Resources

Each environment gets separate Azure resources:
- **Resource Group:** `rg-{env-name}-{unique-suffix}`
- **Resources:** Named with environment prefix
- **Isolated:** No cross-environment dependencies

Example:
```
dev environment:
- Resource Group: rg-dev-abc123
- App Service: app-dev-abc123
- Database: db-dev-abc123

prod environment:
- Resource Group: rg-prod-xyz789
- App Service: app-prod-xyz789
- Database: db-prod-xyz789
```

## Environment Directory Structure

```
.azure/
├── dev/
│   ├── .env                 # Environment variables
│   ├── config.json          # Environment metadata
│   └── ...                  # State files
├── staging/
│   ├── .env
│   ├── config.json
│   └── ...
└── prod/
    ├── .env
    ├── config.json
    └── ...
```

### .env File

Contains all environment variables:
```bash
AZURE_ENV_NAME="dev"
AZURE_LOCATION="eastus2"
AZURE_SUBSCRIPTION_ID="abc-123"
DATABASE_NAME="mydb"
API_KEY="secret123"
# Infrastructure outputs appended here after provision
API_ENDPOINT="https://app-dev.azurewebsites.net"
```

### config.json File

Metadata about the environment:
```json
{
  "version": 1,
  "name": "dev",
  "subscription": "abc-123",
  "location": "eastus2"
}
```

## Common Patterns

### Promoting Changes Across Environments

**Development workflow:**
```bash
# Develop and test in dev
azd env select dev
azd deploy

# Promote to staging
azd env select staging
azd deploy

# After validation, promote to prod
azd env select prod
azd deploy
```

### Environment-Specific Configuration

**Using environment name in code:**
```javascript
const env = process.env.AZURE_ENV_NAME;
const config = {
  logLevel: env === 'prod' ? 'error' : 'debug',
  cacheEnabled: env === 'prod',
  debugMode: env === 'dev'
};
```

**In infrastructure (Bicep):**
```bicep
param environmentName string

resource appService 'Microsoft.Web/sites@2022-03-01' = {
  name: '${environmentName}-app'
  properties: {
    siteConfig: {
      appSettings: [
        {
          name: 'ENVIRONMENT'
          value: environmentName
        }
      ]
    }
  }
}
```

### Shared vs Environment-Specific Variables

**Shared across all environments:**
```bash
# Set in each environment with same value
azd env select dev
azd env set SHARED_API_KEY xyz

azd env select staging
azd env set SHARED_API_KEY xyz

azd env select prod
azd env set SHARED_API_KEY xyz
```

**Environment-specific:**
```bash
azd env select dev
azd env set DATABASE_SKU Basic

azd env select prod
azd env set DATABASE_SKU Standard
```

## Security Best Practices

### Secrets Management

**Don't commit secrets:**
- `.azure/` is in `.gitignore` by default
- Never commit `.env` files

**Use Azure Key Vault for sensitive data:**
```bicep
// Reference Key Vault secret in infrastructure
resource keyVault 'Microsoft.KeyVault/vaults@2021-06-01-preview' existing = {
  name: keyVaultName
}

output DATABASE_PASSWORD string = keyVault.getSecret('db-password')
```

**For local development:**
```bash
azd env set DATABASE_PASSWORD dev-password  # Only for dev
# Use Key Vault reference for staging/prod
```

### Access Control

**Different subscriptions per environment:**
```bash
azd env new dev --subscription <dev-subscription>
azd env new prod --subscription <prod-subscription>
```

Benefits:
- Separate billing
- Different RBAC permissions
- Isolation between environments

## Troubleshooting

### "Environment not found"
```bash
azd env list  # Check environment exists
azd env new <env-name>  # Create if missing
```

### Variables not updating
```bash
azd env refresh  # Refresh from Azure
azd provision    # Reapply infrastructure
```

### Lost environment state
```bash
# Recreate from Azure resources
azd env refresh --environment <env-name>
```

### Can't switch environments
```bash
azd env select <env-name>

# If still issues, check .azure/ directory exists
ls .azure/
```

## Advanced Topics

### Custom Environment Names

Use descriptive names:
```bash
azd env new feature-auth    # Feature branch
azd env new bugfix-login    # Bug fix testing
azd env new demo-client     # Client demo
```

### Ephemeral Environments

For temporary testing:
```bash
azd env new temp-test
azd up
# ... test ...
azd down --force  # Clean up
```

### Environment Variables from Files

Batch set from file:
```bash
# Create vars.env
DATABASE_NAME=mydb
API_KEY=secret

# Source and set (bash)
while IFS='=' read -r key value; do
  azd env set "$key" "$value"
done < vars.env
```

## Reference

For complete environment variable reference, see:
- `references/env-vars.md` - Detailed variable documentation
