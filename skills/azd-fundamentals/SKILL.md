---
name: azd-fundamentals
description: This skill should be used when the user asks "new to azd", "azd basics", "how does azd work", "azd init", "getting started with azd", mentions being a beginner, or asks fundamental questions about Azure Developer CLI concepts and workflow.
version: 1.0.0
---

# Azure Developer CLI Fundamentals

## Overview

This skill provides foundational knowledge about Azure Developer CLI (azd) for users new to the tool or learning core concepts.

## When This Skill Applies

- User is new to azd
- Questions about basic azd concepts
- "Getting started" or "how do I begin" questions
- Understanding the azd workflow
- First-time setup and initialization

## What is Azure Developer CLI?

**azd** is a command-line tool that helps you:
- **Deploy applications to Azure** - From code to cloud in minutes
- **Manage infrastructure as code** - Bicep or Terraform templates
- **Handle multiple environments** - Dev, staging, production
- **Accelerate development** - Using pre-built templates

### Key Value Propositions

1. **Simplicity** - One command (`azd up`) to provision and deploy
2. **Best Practices** - Templates follow Azure best practices
3. **Consistency** - Same workflow across all projects
4. **Efficiency** - Manage infrastructure and code together

## Core Concepts

### 1. Templates

azd templates are pre-built application skeletons that include:
- Application code structure
- Infrastructure as Code (Bicep or Terraform)
- azd configuration (`azure.yaml`)

**Browse templates:** https://github.com/Azure-Samples

**Common templates:**
- `todo-nodejs-mongo` - Node.js with MongoDB
- `todo-python-mongo` - Python with MongoDB
- `todo-csharp-sql` - .NET with SQL Database

### 2. azure.yaml

The project configuration file that defines:
- **Services** - What gets deployed (web, api, worker, etc.)
- **Host types** - Where it runs (App Service, Container Apps, Functions)
- **Hooks** - Custom scripts to run during deployment

Example:
```yaml
name: my-app
services:
  web:
    language: js
    host: appservice
    project: ./src/web
```

### 3. Infrastructure as Code (IaC)

azd uses IaC to define Azure resources:

**Bicep** (Azure-native):
- Files in `infra/` directory
- `.bicep` extension
- Declarative resource definitions

**Terraform** (Multi-cloud):
- Files in `infra/` directory
- `.tf` extension
- Provider-based configuration

### 4. Environments

Environments separate deployments:
- **dev** - Development/testing
- **staging** - Pre-production
- **prod** - Production

Each environment has its own:
- Azure resources
- Configuration variables
- State in `.azure/<env-name>/`

### 5. Services

Services are the deployable components of your application:
- **web** - Frontend application
- **api** - Backend API
- **worker** - Background jobs
- **database** - Data storage

Each service in `azure.yaml` corresponds to an Azure resource.

## The azd Workflow

### First-Time Setup

**1. Install azd**
```bash
# Linux/macOS
curl -fsSL https://aka.ms/install-azd.sh | bash

# Windows (PowerShell)
powershell -ex AllSigned -c "Invoke-RestMethod 'https://aka.ms/install-azd.ps1' | Invoke-Expression"
```

**2. Authenticate with Azure**
```bash
azd auth login
```

**3. Initialize a project**

From template:
```bash
azd init --template <template-name>
```

From existing code:
```bash
azd init
```

### Day-to-Day Workflow

**Deploy everything:**
```bash
azd up
```
This command:
1. Provisions infrastructure (if needed)
2. Builds application
3. Deploys application
4. Outputs service endpoints

**Deploy only code changes:**
```bash
azd deploy
```
Faster - skips infrastructure provisioning.

**Update infrastructure only:**
```bash
azd provision
```
Useful when changing Azure resources.

**View deployment info:**
```bash
azd show
```
Shows service endpoints and resource names.

**Clean up resources:**
```bash
azd down
```
Deletes all Azure resources (use carefully!).

## Essential Commands

### Authentication
```bash
azd auth login                 # Login to Azure
azd auth login --check-status  # Verify authentication
azd auth logout                # Logout
```

### Project Initialization
```bash
azd init                       # Initialize in existing project
azd init --template <name>     # Start from template
azd init --list               # List available templates
```

### Deployment
```bash
azd up                         # Provision + deploy (all-in-one)
azd provision                  # Provision infrastructure only
azd deploy                     # Deploy application only
azd down                       # Delete all resources
```

### Environments
```bash
azd env list                   # List environments
azd env new <name>             # Create new environment
azd env select <name>          # Switch to environment
azd env set <key> <value>      # Set environment variable
azd env get-values             # Show all variables
azd env refresh                # Refresh environment state
```

### Information
```bash
azd show                       # Show deployment details
azd version                    # Check azd version
azd --help                     # Show help
```

For complete command reference, see `references/commands-reference.md`.

## Understanding the Deployment Process

When you run `azd up`, here's what happens:

**1. Authentication Check**
- Verifies you're logged into Azure
- Confirms subscription access

**2. Environment Setup**
- Creates or uses existing environment
- Sets up `.azure/<env-name>/` directory

**3. Pre-Provision Hooks** (if configured)
- Runs custom scripts before provisioning

**4. Infrastructure Provisioning**
- Reads `infra/` directory
- Creates Azure resources (Bicep/Terraform)
- Can take 5-15 minutes for first deployment

**5. Post-Provision Hooks** (if configured)
- Runs scripts after infrastructure is ready

**6. Pre-Deploy Hooks** (if configured)
- Runs before application deployment

**7. Application Build**
- Builds each service
- Creates containers (if needed)

**8. Application Deployment**
- Pushes code to Azure
- Updates service configurations

**9. Post-Deploy Hooks** (if configured)
- Runs after successful deployment

**10. Output**
- Displays service endpoints
- Shows deployment summary

## Common Beginner Questions

### "Where are my Azure resources created?"

In a resource group named: `rg-<env-name>-<unique-suffix>`

You can see all resources in the Azure Portal.

### "How much does this cost?"

Costs depend on:
- Azure services used (App Service, Container Apps, etc.)
- Service tier/SKU (Basic, Standard, Premium)
- Usage (requests, storage, bandwidth)

Most templates start with low-cost development tiers.
Use `azd down` to delete resources when not needed.

### "Can I customize the infrastructure?"

Yes! Edit files in the `infra/` directory:
- Bicep: Modify `.bicep` files
- Terraform: Modify `.tf` files

Then run `azd provision` to apply changes.

### "What's the difference between azd and Azure CLI (az)?"

**azd** - Application deployment tool
- Manages application + infrastructure together
- Workflow-oriented (init, up, deploy)
- Template-based

**az** - Azure management tool
- Manages individual Azure resources
- Direct Azure API access
- Lower-level operations

azd uses `az` under the hood.

### "Do I need to learn Bicep/Terraform?"

**For beginners:** Not immediately. Use templates as-is.

**For customization:** Basic understanding helps.

**For advanced scenarios:** Learn Bicep or Terraform.

Consider bicep-maxxing or terraform-maxxing plugins for deep work.

## Next Steps After This Skill

**Once comfortable with basics:**
1. Explore azd-templates skill for template customization
2. Learn azd-environments skill for multi-environment management
3. Use azd-debugging skill when issues arise

**For specific tasks:**
- Create custom template: `/azd-template create`
- Debug deployment: `/azd-debug`
- Initialize new project: `/azd-init`

## Learning Resources

- **Official Documentation:** https://learn.microsoft.com/azure/developer/azure-developer-cli/
- **Template Gallery:** https://github.com/Azure-Samples
- **Video Tutorials:** Search "Azure Developer CLI" on YouTube
- **Community:** https://github.com/Azure/azure-dev/discussions

## Troubleshooting

**"azd command not found"**
- azd not installed or not in PATH
- Reinstall or add to PATH

**"not logged in"**
- Run `azd auth login`

**"subscription not found"**
- Set subscription: `azd env set AZURE_SUBSCRIPTION_ID <id>`
- Verify access with `az account list`

**Deployment fails**
- Use `/azd-debug` command for diagnosis
- Check azd-debugging skill

## Best Practices for Beginners

1. **Start with a template** - Don't build from scratch initially
2. **Use separate environments** - Dev vs. production
3. **Test locally first** - Ensure app runs before deploying
4. **Check costs regularly** - Monitor Azure spending
5. **Clean up when done** - Use `azd down` for test deployments
6. **Read error messages** - They usually point to the issue
7. **Ask for help** - Use `/azd` command for guidance
