---
name: azd-templates
description: This skill should be used when the user asks to "create template", "validate template", "analyze template", mentions "azure.yaml", discusses "azd template", references "infra folder", asks about template structure, or works with azd project scaffolding.
version: 1.0.0
---

# Azure Developer CLI Templates

## Overview

This skill provides guidance for creating, validating, and working with azd templates, including azure.yaml configuration, infrastructure code structure, and template best practices.

**See also:** [Template Repository](../../docs/template-repository.md) for a comprehensive catalog of 30+ official azd templates with detailed information, selection guides, and quick start commands.

## When This Skill Applies

- Creating new azd templates from scratch
- Validating existing template structure
- Understanding azure.yaml configuration
- Designing infrastructure for azd projects
- Troubleshooting template issues
- Converting existing projects to azd templates

## azd Template Structure

### Standard Layout

```
project-name/
├── azure.yaml              # Required: Template manifest
├── infra/                  # Required: Infrastructure as Code
│   ├── main.bicep         # Bicep entry point
│   ├── main.parameters.json
│   └── modules/           # Optional: Reusable modules
│   OR
│   ├── main.tf            # Terraform entry point
│   ├── variables.tf
│   └── outputs.tf
├── src/                    # Application code
│   ├── api/              # Service directories
│   └── web/
├── scripts/               # Optional: Hook scripts
└── .azure/                # Created by azd (ignored in git)
```

## azure.yaml Configuration

### Minimal Structure

```yaml
name: my-project
services:
  api:
    language: js
    host: containerapp
    project: ./src/api
```

### Complete Structure

```yaml
name: my-project
metadata:
  template: my-template@1.0.0

services:
  # Web frontend
  web:
    language: js
    host: appservice
    project: ./src/web
    dist: ./build

  # API backend
  api:
    language: python
    host: containerapp
    project: ./src/api
    docker:
      path: ./Dockerfile
      context: ./src/api

hooks:
  preProvision:
    run: ./scripts/pre-provision.sh
    continueOnError: false

  postDeploy:
    run: npm run migrate
    shell: sh
    continueOnError: false
```

### Key Fields

**name** (required)
- Project identifier
- Used in resource naming

**services** (required)
- Dictionary of service definitions
- Each service has a unique key

**service.language** (required)
- Application language: `js`, `py`, `csharp`, `java`, `go`, etc.

**service.host** (required)
- Azure hosting service:
  - `appservice` - Azure App Service
  - `containerapp` - Azure Container Apps
  - `function` - Azure Functions
  - `aks` - Azure Kubernetes Service
  - `staticwebapp` - Azure Static Web Apps

**service.project** (required)
- Path to service code relative to azure.yaml
- Must contain buildable application

**service.docker** (optional)
- Required for container-based deployments
- `path`: Dockerfile location
- `context`: Build context directory

**hooks** (optional)
- Custom scripts at deployment lifecycle events
- Events: `preProvision`, `postProvision`, `preDeploy`, `postDeploy`

## Infrastructure Code Structure

### Bicep Templates

**infra/main.bicep** - Entry point
```bicep
param environmentName string
param location string = resourceGroup().location

// Define all Azure resources
resource appServicePlan 'Microsoft.Web/serverfarms@2022-03-01' = {
  name: '${environmentName}-plan'
  location: location
  sku: {
    name: 'B1'
  }
}

// Outputs for azd
output WEB_URI string = 'https://${webApp.properties.defaultHostName}'
```

**infra/main.parameters.json** - Parameters
```json
{
  "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#",
  "contentVersion": "1.0.0.0",
  "parameters": {
    "environmentName": {
      "value": "${AZURE_ENV_NAME}"
    },
    "location": {
      "value": "${AZURE_LOCATION}"
    }
  }
}
```

### Terraform Templates

**infra/main.tf** - Resources
```terraform
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_app_service_plan" "plan" {
  name                = "${var.environment_name}-plan"
  location            = var.location
  resource_group_name = var.resource_group_name

  sku {
    tier = "Basic"
    size = "B1"
  }
}
```

**infra/variables.tf** - Variables
```terraform
variable "environment_name" {
  description = "Environment name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}
```

**infra/outputs.tf** - Outputs
```terraform
output "WEB_URI" {
  value = "https://${azurerm_app_service.web.default_hostname}"
}
```

## azd Environment Variables

### Automatic Variables

azd provides these environment variables automatically:

- `AZURE_SUBSCRIPTION_ID` - Target subscription
- `AZURE_RESOURCE_GROUP` - Resource group name
- `AZURE_LOCATION` - Azure region
- `AZURE_ENV_NAME` - Environment name
- `AZURE_PRINCIPAL_ID` - Service principal ID

### Custom Variables

Set via `azd env set`:
```bash
azd env set DATABASE_NAME mydb
azd env set API_KEY <secret-value>
```

Reference in infrastructure:
```bicep
param databaseName string = readEnvironmentVariable('DATABASE_NAME')
```

Or in application code (azd sets as environment variables).

### Infrastructure Outputs as Variables

Outputs from infrastructure become environment variables:
```bicep
output API_ENDPOINT string = 'https://${api.properties.defaultHostName}'
```

Application can access as `process.env.API_ENDPOINT` (Node.js example).

## Hooks

### Hook Events

| Event | When | Common Uses |
|-------|------|-------------|
| preProvision | Before infrastructure provisioning | Validate prerequisites, build artifacts |
| postProvision | After infrastructure provisioning | Configure resources, set up databases |
| preDeploy | Before application deployment | Build app, run tests |
| postDeploy | After application deployment | Run migrations, seed data, smoke tests |

### Hook Configuration

```yaml
hooks:
  preProvision:
    run: ./scripts/validate.sh
    shell: sh
    continueOnError: false

  postDeploy:
    run: npm run db:migrate
    shell: sh
    interactive: false
    continueOnError: false
```

### Hook Scripts

Example `scripts/post-deploy.sh`:
```bash
#!/bin/bash
set -e

echo "Running database migrations..."
npm run migrate

echo "Seeding initial data..."
npm run seed

echo "Post-deployment complete!"
```

Make executable:
```bash
chmod +x scripts/post-deploy.sh
```

## Template Development Workflow

### 1. Initialize Template

```bash
# Start from scratch
mkdir my-template && cd my-template

# Or from existing template
azd init --template <template-url>
```

### 2. Create azure.yaml

Define services and structure.

### 3. Develop Infrastructure

Choose Bicep or Terraform and create:
- Main template with resources
- Parameters/variables
- Outputs for service endpoints

### 4. Test Template

```bash
azd up
```

### 5. Validate Template

- Check azure.yaml syntax
- Validate infrastructure code:
  ```bash
  az bicep build --file infra/main.bicep
  # or
  terraform validate
  ```
- Test hooks independently
- Verify outputs are set correctly

### 6. Document Template

Create README with:
- Architecture overview
- Azure resources created
- Required permissions
- Configuration options
- Deployment instructions

## Common Template Patterns

### Multi-Service Application

```yaml
services:
  frontend:
    host: staticwebapp
    language: js
    project: ./src/frontend

  api:
    host: containerapp
    language: py
    project: ./src/api

  worker:
    host: function
    language: csharp
    project: ./src/worker
```

### Container-Based Deployment

```yaml
services:
  app:
    host: containerapp
    language: js
    project: ./src
    docker:
      path: ./Dockerfile
      context: ./src
```

### With Database

```yaml
services:
  api:
    host: appservice
    language: py
    project: ./src/api

hooks:
  postProvision:
    run: ./scripts/setup-database.sh
```

## Best Practices

### Naming Conventions

- **Services**: Lowercase, descriptive (`api`, `web`, `worker`)
- **Resources**: Include environment name for uniqueness
- **Template**: Use semantic versioning in metadata

### Infrastructure Design

- Use parameters for all configurable values
- Output all service endpoints and connection strings
- Follow Azure naming conventions per resource type
- Use resource groups effectively
- Tag resources with environment and purpose

### azure.yaml Organization

- Order services logically (frontend → backend → workers)
- Group related configuration together
- Comment complex configurations
- Keep it DRY (don't repeat yourself)

### Hooks

- Make scripts idempotent (safe to run multiple times)
- Add error handling (`set -e` in bash)
- Log important steps
- Keep focused (one responsibility per hook)
- Test hooks independently

### Security

- Never commit secrets to azure.yaml
- Use Azure Key Vault for sensitive data
- Reference secrets via infrastructure outputs
- Use managed identities when possible

## Troubleshooting Templates

### Template Not Found

```bash
azd init --template <url>  # Use full GitHub URL
```

### Service Not Deploying

- Check `project` path is correct
- Verify application builds locally
- Check `language` and `host` compatibility

### Infrastructure Fails

- Validate Bicep/Terraform syntax
- Check parameter values
- Verify resource naming (unique names)
- Check region availability

### Hooks Failing

- Test script independently
- Check file permissions (`chmod +x`)
- Verify required tools are available
- Add logging to debug

## Advanced Topics

### Custom Docker Images

```yaml
services:
  api:
    host: containerapp
    language: python
    project: ./src/api
    docker:
      path: ./Dockerfile.prod
      context: .
      target: production
```

### Multiple Environments

```bash
azd env new dev
azd env new staging
azd env new prod

azd env select dev
azd up
```

### Template Inheritance

Reference base templates in metadata:
```yaml
metadata:
  template: azure-samples/todo-python-mongo
```

## When to Use Template-Architect Agent

Launch the template-architect agent for:
- Designing new templates from requirements
- Comprehensive template validation
- Converting existing projects to azd
- Complex multi-service architectures

## Reference Files

For detailed azure.yaml schema:
- `references/azure-yaml-schema.md` - Complete field reference
