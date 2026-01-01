# Azure Developer CLI Comprehensive Guide

Complete technical reference for Azure Developer CLI (azd) covering all features, commands, configuration, and advanced topics.

## Table of Contents

- [Overview](#overview)
- [Installation & Setup](#installation--setup)
- [Core Concepts](#core-concepts)
- [Configuration Reference](#configuration-reference)
- [Commands Reference](#commands-reference)
- [Infrastructure as Code](#infrastructure-as-code)
- [Templates](#templates)
- [Deployment Targets](#deployment-targets)
- [Advanced Topics](#advanced-topics)
- [Debugging & Troubleshooting](#debugging--troubleshooting)
- [Resources](#resources)

---

## Overview

### What is Azure Developer CLI?

The Azure Developer CLI (azd) is an open-source command-line tool that accelerates the process of building and deploying applications on Azure. It provides:

**Unified Workflow:**
- Single command to provision infrastructure and deploy code
- Consistent experience across all Azure services
- Built-in best practices and patterns

**Infrastructure as Code First:**
- Bicep or Terraform templates included
- Version-controlled infrastructure
- Repeatable deployments

**Developer-Centric:**
- Minimal configuration required
- Smart defaults based on conventions
- Extensible through hooks and plugins

### Architecture

```
┌─────────────────────────────────────────────────┐
│                   azd CLI                        │
├─────────────────────────────────────────────────┤
│  Commands │ auth, init, up, provision, deploy   │
│           │ env, monitor, down                   │
├─────────────────────────────────────────────────┤
│  Engine   │ Project Parser (azure.yaml)         │
│           │ Infrastructure Provider (Bicep/TF)   │
│           │ Service Deployer (by host type)     │
│           │ Hook Executor                        │
├─────────────────────────────────────────────────┤
│  Azure SDK │ Authentication                      │
│            │ Resource Management                 │
│            │ Deployment Operations               │
└─────────────────────────────────────────────────┘
```

### Supported Languages

| Language | Frameworks | Host Types |
|----------|------------|------------|
| **JavaScript/TypeScript** | Node.js, Express, React, Next.js, Vue | App Service, Container Apps, Functions, SWA |
| **Python** | FastAPI, Django, Flask | App Service, Container Apps, Functions |
| **.NET/C#** | ASP.NET Core, Blazor, Minimal APIs | App Service, Container Apps, Functions |
| **Java** | Spring Boot, Quarkus | App Service, Container Apps, Functions, Spring Apps |
| **Go** | Any Go application | App Service, Container Apps, Functions |

### Supported Azure Hosts

- **Azure App Service** - Fully managed platform for web apps
- **Azure Container Apps** - Serverless containers with Kubernetes
- **Azure Functions** - Event-driven serverless compute
- **Azure Kubernetes Service (AKS)** - Managed Kubernetes
- **Azure Static Web Apps** - Global CDN for frontend apps
- **Azure Spring Apps** - Fully managed Spring Cloud platform

---

## Installation & Setup

### Installation Methods

#### Windows

**PowerShell (Recommended):**
```powershell
powershell -ex AllSigned -c "Invoke-RestMethod 'https://aka.ms/install-azd.ps1' | Invoke-Expression"
```

**winget:**
```powershell
winget install microsoft.azd
```

**Chocolatey:**
```powershell
choco install azd
```

**Manual Installation:**
1. Download from [GitHub Releases](https://github.com/Azure/azure-dev/releases)
2. Extract to a directory in your PATH
3. Verify: `azd version`

#### macOS

**Homebrew (Recommended):**
```bash
brew tap azure/azd && brew install azd
```

**Install Script:**
```bash
curl -fsSL https://aka.ms/install-azd.sh | bash
```

#### Linux

**Install Script:**
```bash
curl -fsSL https://aka.ms/install-azd.sh | bash
```

**Debian/Ubuntu:**
```bash
curl -fsSL https://aka.ms/install-azd.sh | bash -s -- --base-url https://aka.ms/azd-install --dry-run false
```

### VS Code Extension

Install the [Azure Developer CLI extension](https://marketplace.visualstudio.com/items?itemName=ms-azuretools.azure-dev):

**Features:**
- Initialize projects from templates
- Run azd commands from VS Code
- View deployment status
- Integrated terminal commands

**Installation:**
1. Open VS Code
2. Extensions (Ctrl+Shift+X)
3. Search "Azure Developer CLI"
4. Click Install

### Dev Container Support

azd works in Dev Containers (Docker-based development environments):

**Benefits:**
- Consistent development environment
- All dependencies pre-installed
- Works locally or in GitHub Codespaces

**Setup:**
```json
// .devcontainer/devcontainer.json
{
  "name": "azd Development",
  "image": "mcr.microsoft.com/vscode/devcontainers/typescript-node:18",
  "features": {
    "ghcr.io/azure/azure-dev/azd:latest": {}
  },
  "postCreateCommand": "azd version"
}
```

### Authentication Methods

#### Interactive (Browser)

```bash
azd auth login
```

Opens browser for Azure authentication. Best for local development.

#### Device Code

```bash
azd auth login --use-device-code
```

Displays code to enter at microsoft.com/devicelogin. Useful for:
- Headless systems
- SSH sessions
- Restricted browser environments

#### Service Principal

```bash
azd auth login \
  --client-id <client-id> \
  --client-secret <secret> \
  --tenant-id <tenant-id>
```

For CI/CD pipelines and automation.

#### Managed Identity

Automatically used when running on Azure:
- Azure VM
- App Service
- Container Instances
- Azure Functions

#### Check Authentication Status

```bash
azd auth login --check-status
```

Shows:
- Logged in status
- Account information
- Subscription access

### Configuration

#### Global Configuration

Set defaults for all projects:

```bash
azd config set defaults.location eastus2
azd config set defaults.subscription <subscription-id>
```

View configuration:
```bash
azd config list
```

Output:
```json
{
  "defaults.location": "eastus2",
  "defaults.subscription": "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
}
```

#### Project-Level Configuration

Stored in `.azure/<env-name>/config.json`:

```json
{
  "version": 1,
  "name": "dev",
  "subscription": "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx",
  "location": "eastus2"
}
```

---

## Core Concepts

### Templates

**What are templates?**
Pre-built application scaffolds that include:
- Application source code
- azure.yaml configuration
- Infrastructure as Code (Bicep or Terraform)
- Deployment hooks (optional)

**Template structure:**
```
template/
├── azure.yaml              # azd configuration
├── infra/                  # Infrastructure
│   ├── main.bicep
│   └── main.parameters.json
├── src/                    # Application code
│   └── app/
├── .devcontainer/         # Optional: Dev container config
└── README.md
```

**Using templates:**
```bash
# From official gallery
azd init --template todo-nodejs-mongo

# From GitHub URL
azd init --template https://github.com/user/repo

# List available templates
azd template list
```

### Services

**Definition:**
A service is a deployable component of your application defined in azure.yaml.

**Example:**
```yaml
services:
  api:
    language: py
    host: containerapp
    project: ./src/api

  web:
    language: js
    host: staticwebapp
    project: ./src/web
```

**Service types:**
- **Backend APIs** - REST APIs, GraphQL, gRPC
- **Frontend apps** - React, Vue, Angular, Blazor
- **Workers** - Background processors, schedulers
- **Functions** - Event-driven serverless

**Each service:**
- Has its own Azure resource
- Can be deployed independently
- Has its own configuration
- Receives environment variables

### Environments

**What are environments?**
Isolated instances of your application (dev, staging, production).

**Each environment has:**
- Separate Azure resources
- Own configuration (`.azure/<env-name>/`)
- Independent state
- Unique endpoints

**Environment directory:**
```
.azure/
├── dev/
│   ├── .env              # Environment variables
│   ├── config.json       # Metadata
│   └── .infrastructure/  # State files
├── staging/
│   └── ...
└── prod/
    └── ...
```

**Creating environments:**
```bash
azd env new dev
azd env new staging --location westus2
azd env new prod --subscription <prod-sub-id>
```

**Switching environments:**
```bash
azd env select staging
azd up  # Deploys to staging
```

### Infrastructure as Code

**Why IaC?**
- **Version Control:** Track infrastructure changes in git
- **Repeatability:** Same infrastructure every time
- **Automation:** CI/CD pipeline integration
- **Documentation:** Code documents your architecture

**azd supports two IaC languages:**

| Feature | Bicep | Terraform |
|---------|-------|-----------|
| Cloud | Azure-native | Multi-cloud |
| Syntax | Declarative DSL | HCL |
| Learning Curve | Easy for Azure | Steeper, more powerful |
| Type Safety | Strong | Module-based |
| Best For | Azure-only projects | Multi-cloud or existing TF |

**Choosing between Bicep and Terraform:**
- **Use Bicep if:** You're Azure-only, want simplicity, prefer native tools
- **Use Terraform if:** Multi-cloud, existing TF code, need advanced features

### Hooks

**What are hooks?**
Custom scripts that run at specific points in the deployment lifecycle.

**Available hooks:**
- `preProvision` - Before infrastructure provisioning
- `postProvision` - After infrastructure is ready
- `preDeploy` - Before application deployment
- `postDeploy` - After successful deployment
- `preDown` - Before resource deletion
- `postDown` - After resources deleted
- `prePackage` - Before packaging application
- `postPackage` - After packaging complete

**Example:**
```yaml
hooks:
  postProvision:
    run: ./scripts/seed-database.sh
    shell: bash

  postDeploy:
    run: npm run migrate
    shell: sh
```

---

## Configuration Reference

### azure.yaml Schema

Complete azure.yaml reference with all available fields.

#### Top-Level Fields

```yaml
# Required: Project name (used for resource naming)
name: my-project

# Optional: Template metadata
metadata:
  template: author/template@1.0.0
  description: "Project description"

# Required: Service definitions
services:
  # ... service configurations

# Optional: Deployment hooks
hooks:
  # ... hook configurations

# Optional: Azure subscription/location overrides
azure:
  subscription: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
  location: eastus2
  resourceGroup: my-custom-rg-name
```

#### Service Configuration

Complete service field reference:

```yaml
services:
  service-name:
    # === Required Fields ===

    # Programming language
    language: js | ts | py | csharp | java | go | rust | php | ruby

    # Azure host type
    host: appservice | containerapp | function | aks | staticwebapp | springapp

    # Path to service code (relative to azure.yaml)
    project: ./src/service-name

    # === Optional Fields ===

    # Build output directory (for compiled languages)
    dist: ./build

    # Docker configuration (required for Container Apps, AKS)
    docker:
      path: ./Dockerfile
      context: ./src/service-name
      target: production  # Multi-stage build target
      platform: linux/amd64  # Target platform

    # Infrastructure module override
    module: ./infra/modules/custom-service.bicep

    # Azure resource name override
    resourceName: custom-resource-name

    # Service-specific configuration
    config:
      exposedPort: 3000  # Container Apps exposed port
      minReplicas: 1     # Container Apps min replicas
      maxReplicas: 10    # Container Apps max replicas

    # Environment variables (service-specific)
    env:
      NODE_ENV: production
      LOG_LEVEL: info
```

#### Hook Configuration

Complete hook field reference:

```yaml
hooks:
  # Hook event (one of: preProvision, postProvision, preDeploy, postDeploy, etc.)
  <hookEvent>:
    # Command to execute
    run: ./scripts/hook.sh

    # Shell to use (default: platform default)
    shell: bash | sh | pwsh | cmd

    # Continue on error (default: false)
    continueOnError: true

    # Require user interaction (default: false)
    interactive: false

    # Working directory (default: project root)
    cwd: ./scripts

    # Platform-specific overrides
    windows:
      run: .\scripts\hook.ps1
      shell: pwsh

    posix:
      run: ./scripts/hook.sh
      shell: bash
```

**Hook Events:**

| Event | When | Typical Use Cases |
|-------|------|-------------------|
| `preProvision` | Before infrastructure creation | Validate prerequisites, build artifacts |
| `postProvision` | After infrastructure ready | Configure resources, set up databases |
| `preDeploy` | Before app deployment | Build application, run tests |
| `postDeploy` | After successful deployment | Database migrations, smoke tests, cache warmup |
| `preDown` | Before resource deletion | Backup data, notify teams |
| `postDown` | After resources deleted | Cleanup external resources, update DNS |
| `prePackage` | Before packaging app | Clean build directories, update version |
| `postPackage` | After packaging | Upload artifacts, generate checksums |

**Multi-line commands:**
```yaml
hooks:
  postDeploy:
    run: |
      npm run db:migrate
      npm run seed
      npm run cache:warm
    shell: sh
```

**Environment variable access:**
```yaml
hooks:
  postDeploy:
    run: echo "Deployed to $WEB_URI"
```

All azd environment variables are available to hooks.

### Environment Variables

#### Built-in Variables

Automatically provided by azd:

```bash
# Project & Environment
AZURE_ENV_NAME           # Environment name (e.g., "dev", "prod")
AZURE_LOCATION           # Azure region (e.g., "eastus2")

# Azure Resources
AZURE_SUBSCRIPTION_ID    # Target subscription GUID
AZURE_RESOURCE_GROUP     # Resource group name
AZURE_PRINCIPAL_ID       # Service principal ID (if used)
AZURE_TENANT_ID          # Azure AD tenant ID

# Infrastructure State
AZURE_INFRASTRUCTURE_PROVIDER  # "bicep" or "terraform"
```

#### Setting Custom Variables

```bash
# Set for current environment
azd env set DATABASE_NAME myapp-db
azd env set API_KEY secret123
azd env set LOG_LEVEL debug

# Set for specific environment
azd env set API_KEY prod-key --environment prod
```

#### Viewing Variables

```bash
# All variables
azd env get-values

# Specific variable
azd env get-values | grep API_KEY

# JSON format
azd env get-values --output json
```

#### Infrastructure Outputs as Variables

Infrastructure can output values that become environment variables:

**Bicep example:**
```bicep
output API_ENDPOINT string = 'https://${apiApp.properties.defaultHostName}'
output DATABASE_HOST string = sqlServer.properties.fullyQualifiedDomainName
output STORAGE_CONNECTION_STRING string = storageAccount.listKeys().keys[0].value
```

**After provisioning:**
```bash
azd env get-values
```

Shows:
```
API_ENDPOINT=https://api-dev-abc123.azurewebsites.net
DATABASE_HOST=sql-dev-abc123.database.windows.net
STORAGE_CONNECTION_STRING=DefaultEndpointsProtocol=https;...
```

**Using in application:**
```javascript
// Node.js
const apiEndpoint = process.env.API_ENDPOINT;
const dbHost = process.env.DATABASE_HOST;
```

```python
# Python
import os
api_endpoint = os.getenv('API_ENDPOINT')
db_host = os.getenv('DATABASE_HOST')
```

```csharp
// C#
var apiEndpoint = Environment.GetEnvironmentVariable("API_ENDPOINT");
var dbHost = Environment.GetEnvironmentVariable("DATABASE_HOST");
```

---

## Commands Reference

Complete reference of all azd commands with usage, options, and examples.

### Authentication Commands

#### azd auth login

Authenticate with Azure.

**Usage:**
```bash
azd auth login [options]
```

**Options:**
- `--use-device-code` - Use device code flow (for headless systems)
- `--client-id <id>` - Service principal client ID
- `--client-secret <secret>` - Service principal secret
- `--tenant-id <id>` - Azure AD tenant ID
- `--check-status` - Check if already logged in

**Examples:**
```bash
# Interactive browser login (default)
azd auth login

# Device code flow
azd auth login --use-device-code

# Service principal
azd auth login \
  --client-id <id> \
  --client-secret <secret> \
  --tenant-id <tenant>

# Check status
azd auth login --check-status
```

#### azd auth logout

Sign out of Azure.

```bash
azd auth logout
```

### Project Lifecycle Commands

#### azd init

Initialize a new project.

**Usage:**
```bash
azd init [options]
```

**Options:**
- `--template <name|url>` - Initialize from template
- `--location <region>` - Default Azure region
- `--subscription <id>` - Target subscription
- `--bare` - Create minimal project structure

**Examples:**
```bash
# Interactive template selection
azd init

# From specific template
azd init --template todo-nodejs-mongo

# From GitHub URL
azd init --template https://github.com/user/template

# With defaults
azd init --template todo-python-mongo \
  --location westus2 \
  --subscription xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
```

#### azd up

Provision infrastructure and deploy application (all-in-one).

**Usage:**
```bash
azd up [options]
```

**Options:**
- `--environment <name>` - Target environment
- `--no-prompt` - Skip confirmations
- `--debug` - Show debug output

**What it does:**
1. Provisions infrastructure (`azd provision`)
2. Packages application
3. Deploys application (`azd deploy`)

**Example:**
```bash
# Deploy everything
azd up

# Deploy to specific environment
azd up --environment prod

# Automated deployment
azd up --no-prompt
```

#### azd provision

Provision or update Azure infrastructure.

**Usage:**
```bash
azd provision [options]
```

**Options:**
- `--preview` - Preview changes without applying (dry-run)
- `--no-prompt` - Skip confirmations
- `--environment <name>` - Target environment

**Examples:**
```bash
# Provision infrastructure
azd provision

# Preview changes
azd provision --preview

# Provision to production
azd provision --environment prod
```

**When to use:**
- First-time infrastructure creation
- After modifying Bicep/Terraform files
- Adding/removing Azure services
- Changing resource configurations

#### azd deploy

Deploy application code only.

**Usage:**
```bash
azd deploy [service-name] [options]
```

**Options:**
- `--all` - Force deploy all services
- `--from-package` - Deploy from existing package
- `--environment <name>` - Target environment

**Examples:**
```bash
# Deploy all services
azd deploy

# Deploy specific service
azd deploy api
azd deploy web

# Force redeploy everything
azd deploy --all
```

**When to use:**
- After code changes (faster than `azd up`)
- Infrastructure already exists
- No infrastructure changes needed

#### azd down

Delete all Azure resources.

**Usage:**
```bash
azd down [options]
```

**Options:**
- `--force` - Skip confirmation
- `--purge` - Also purge soft-deleted resources
- `--environment <name>` - Target environment

**Examples:**
```bash
# Delete resources (with confirmation)
azd down

# Force delete
azd down --force

# Delete and purge
azd down --purge
```

**Warning:** This permanently deletes all Azure resources. Use carefully!

### Environment Commands

#### azd env new

Create a new environment.

**Usage:**
```bash
azd env new <name> [options]
```

**Options:**
- `--location <region>` - Azure region
- `--subscription <id>` - Subscription ID

**Examples:**
```bash
# Create dev environment
azd env new dev

# Create with specific settings
azd env new staging \
  --location westus2 \
  --subscription <staging-sub-id>
```

#### azd env list

List all environments.

```bash
azd env list
```

Output:
```
dev (current)
staging
prod
```

#### azd env select

Switch to a different environment.

```bash
azd env select <name>
```

Example:
```bash
azd env select prod
```

All subsequent azd commands operate on the selected environment.

#### azd env set

Set an environment variable.

**Usage:**
```bash
azd env set <KEY> <value> [options]
```

**Options:**
- `--environment <name>` - Set for specific environment

**Examples:**
```bash
# Set for current environment
azd env set DATABASE_NAME mydb
azd env set LOG_LEVEL debug

# Set for specific environment
azd env set API_KEY prod-key --environment prod
```

#### azd env get-values

Display all environment variables.

**Usage:**
```bash
azd env get-values [options]
```

**Options:**
- `--output json` - JSON format
- `--environment <name>` - Specific environment

**Example:**
```bash
azd env get-values
```

Output:
```
AZURE_ENV_NAME=dev
AZURE_LOCATION=eastus2
DATABASE_NAME=mydb
API_ENDPOINT=https://api-dev.azurewebsites.net
```

#### azd env refresh

Refresh environment state from Azure.

```bash
azd env refresh [--environment <name>]
```

Useful when:
- Infrastructure was modified outside azd
- State files are corrupted
- Synchronizing after manual changes

### Service Commands

#### azd package

Package application for deployment.

**Usage:**
```bash
azd package [service-name] [options]
```

**Examples:**
```bash
# Package all services
azd package

# Package specific service
azd package api
```

Creates deployment artifacts without deploying.

#### azd restore

Restore application dependencies.

**Usage:**
```bash
azd restore [service-name]
```

**Examples:**
```bash
# Restore all services
azd restore

# Restore specific service
azd restore web
```

Runs language-specific restore commands:
- **Node.js:** `npm install`
- **Python:** `pip install -r requirements.txt`
- **.NET:** `dotnet restore`
- **Java:** `mvn install`

### Monitoring Commands

#### azd show

Display deployed application information.

**Usage:**
```bash
azd show [options]
```

**Options:**
- `--output json` - JSON format

**Output:**
- Service endpoints
- Resource names
- Environment information
- Subscription details

**Example:**
```bash
azd show
```

Output:
```
Services:
  web: https://web-dev-abc123.azurewebsites.net
  api: https://api-dev-abc123.azurewebsites.net

Resources:
  Resource Group: rg-dev-abc123
  Location: eastus2

Environment: dev
Subscription: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
```

#### azd monitor

Open Application Insights monitoring dashboard.

**Usage:**
```bash
azd monitor [options]
```

**Options:**
- `--logs` - View application logs
- `--overview` - Overview dashboard (default)
- `--live` - Live metrics

**Examples:**
```bash
# Open monitoring dashboard
azd monitor

# View logs
azd monitor --logs

# Live metrics
azd monitor --live
```

### Pipeline Commands

#### azd pipeline config

Configure CI/CD pipeline.

**Usage:**
```bash
azd pipeline config [options]
```

**Options:**
- `--provider <github|azdo>` - CI/CD provider
- `--auth-type <client-credentials|federated>` - Auth method

**Example:**
```bash
# GitHub Actions (federated identity)
azd pipeline config --provider github

# Azure DevOps (service principal)
azd pipeline config --provider azdo --auth-type client-credentials
```

**What it does:**
1. Creates service principal
2. Configures secrets/variables
3. Generates workflow/pipeline file
4. Commits to repository

### Template Commands

#### azd template list

List available templates.

**Usage:**
```bash
azd template list [options]
```

**Options:**
- `--source <url>` - Custom template source

**Example:**
```bash
azd template list
```

Shows templates from the official gallery.

#### azd template show

Show template details.

**Usage:**
```bash
azd template show <name>
```

**Example:**
```bash
azd template show todo-nodejs-mongo
```

### Utility Commands

#### azd version

Display azd version.

```bash
azd version
```

Output:
```
azd version 1.5.0 (commit abc1234)
```

#### azd config

Manage azd configuration.

**Set configuration:**
```bash
azd config set <key> <value>
```

**Get configuration:**
```bash
azd config get <key>
```

**List all configuration:**
```bash
azd config list
```

**Common settings:**
```bash
azd config set defaults.location eastus2
azd config set defaults.subscription <id>
```

---

## Infrastructure as Code

### Bicep Integration

#### Project Structure

```
infra/
├── main.bicep              # Entry point
├── main.parameters.json    # Parameter values
├── resources.bicep         # Resource definitions
└── modules/                # Reusable modules
    ├── app-service.bicep
    ├── cosmos-db.bicep
    └── storage.bicep
```

#### main.bicep Template

```bicep
targetScope = 'resourceGroup'

// Parameters
param environmentName string
param location string = resourceGroup().location

// Variables
var resourceToken = uniqueString(resourceGroup().id)
var tags = { 'azd-env-name': environmentName }

// App Service Plan
resource appServicePlan 'Microsoft.Web/serverfarms@2022-03-01' = {
  name: 'plan-${environmentName}-${resourceToken}'
  location: location
  tags: tags
  sku: {
    name: 'B1'
    tier: 'Basic'
  }
  kind: 'linux'
  properties: {
    reserved: true
  }
}

// Web App
resource webApp 'Microsoft.Web/sites@2022-03-01' = {
  name: 'app-${environmentName}-${resourceToken}'
  location: location
  tags: tags
  properties: {
    serverFarmId: appServicePlan.id
    siteConfig: {
      linuxFxVersion: 'NODE|18-lts'
      appSettings: [
        {
          name: 'WEBSITE_NODE_DEFAULT_VERSION'
          value: '18-lts'
        }
      ]
    }
  }
}

// Outputs (become environment variables)
output WEB_URI string = 'https://${webApp.properties.defaultHostName}'
output WEB_APP_NAME string = webApp.name
```

#### main.parameters.json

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

**Variable substitution:**
- `${AZURE_ENV_NAME}` - Current environment name
- `${AZURE_LOCATION}` - Azure region
- `${AZURE_SUBSCRIPTION_ID}` - Subscription ID
- Custom variables: `${MY_CUSTOM_VAR}`

#### Modular Bicep

**Create reusable module:**
```bicep
// modules/app-service.bicep
param name string
param location string
param planId string

resource appService 'Microsoft.Web/sites@2022-03-01' = {
  name: name
  location: location
  properties: {
    serverFarmId: planId
  }
}

output endpoint string = 'https://${appService.properties.defaultHostName}'
output name string = appService.name
```

**Use module:**
```bicep
// main.bicep
module api './modules/app-service.bicep' = {
  name: 'api-module'
  params: {
    name: 'api-${environmentName}'
    location: location
    planId: appServicePlan.id
  }
}

output API_ENDPOINT string = api.outputs.endpoint
```

#### Best Practices

**1. Use parameters for configuration:**
```bicep
@allowed(['Basic', 'Standard', 'Premium'])
param appServicePlanSku string = 'Basic'

@minLength(3)
@maxLength(24)
param storageAccountName string
```

**2. Generate unique names:**
```bicep
var resourceToken = uniqueString(resourceGroup().id)
var storageAccountName = 'st${environmentName}${resourceToken}'
```

**3. Use tags:**
```bicep
var tags = {
  'azd-env-name': environmentName
  'environment': environmentName
  'managed-by': 'azd'
}
```

**4. Output important values:**
```bicep
output API_ENDPOINT string = api.properties.defaultHostName
output DATABASE_CONNECTION_STRING string = 'Server=${sql.properties.fullyQualifiedDomainName}...'
```

### Terraform Integration

#### Project Structure

```
infra/
├── main.tf                 # Main configuration
├── variables.tf            # Input variables
├── outputs.tf              # Output values
├── providers.tf            # Provider configuration
├── modules/               # Reusable modules
│   ├── app-service/
│   └── cosmos-db/
└── terraform.tfvars       # Variable values (optional)
```

#### providers.tf

```terraform
terraform {
  required_version = ">= 1.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }

  # Backend for state storage
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
}
```

#### main.tf

```terraform
# Resource Group
resource "azurerm_resource_group" "main" {
  name     = "rg-${var.environment_name}"
  location = var.location

  tags = {
    azd-env-name = var.environment_name
    environment  = var.environment_name
  }
}

# App Service Plan
resource "azurerm_app_service_plan" "main" {
  name                = "plan-${var.environment_name}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  kind                = "Linux"
  reserved            = true

  sku {
    tier = "Basic"
    size = "B1"
  }

  tags = azurerm_resource_group.main.tags
}

# App Service
resource "azurerm_app_service" "web" {
  name                = "app-${var.environment_name}-${random_string.resource_token.result}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  app_service_plan_id = azurerm_app_service_plan.main.id

  site_config {
    linux_fx_version = "NODE|18-lts"
  }

  tags = azurerm_resource_group.main.tags
}

# Generate unique suffix
resource "random_string" "resource_token" {
  length  = 13
  special = false
  upper   = false
}
```

#### variables.tf

```terraform
variable "environment_name" {
  description = "Environment name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
  default     = ""
}
```

#### outputs.tf

```terraform
output "WEB_URI" {
  value = "https://${azurerm_app_service.web.default_site_hostname}"
}

output "WEB_APP_NAME" {
  value = azurerm_app_service.web.name
}

output "RESOURCE_GROUP_NAME" {
  value = azurerm_resource_group.main.name
}
```

#### State Management

**Remote state with Azure Storage:**

```terraform
# In providers.tf
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "tfstate${var.environment_name}"
    container_name       = "tfstate"
    key                  = "terraform.tfstate"
  }
}
```

**azd automatically:**
- Creates state storage account
- Configures backend
- Manages state locking

#### Best Practices

**1. Use modules for reusability:**
```terraform
module "app_service" {
  source = "./modules/app-service"

  name                = "app-${var.environment_name}"
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  plan_id             = azurerm_app_service_plan.main.id
}
```

**2. Use locals for computed values:**
```terraform
locals {
  resource_token = lower(random_string.resource_token.result)
  tags = {
    azd-env-name = var.environment_name
    managed-by   = "azd"
  }
}
```

**3. Validate inputs:**
```terraform
variable "app_service_sku" {
  type    = string
  default = "B1"

  validation {
    condition     = contains(["B1", "B2", "S1", "P1v2"], var.app_service_sku)
    error_message = "SKU must be one of: B1, B2, S1, P1v2"
  }
}
```

**4. Output sensitive values securely:**
```terraform
output "database_password" {
  value     = random_password.db_password.result
  sensitive = true
}
```

---

## Templates

### Official Template Gallery

Browse at [azure.github.io/awesome-azd](https://azure.github.io/awesome-azd/)

**By Language:**

**Node.js/JavaScript:**
- `todo-nodejs-mongo` - Express + React + MongoDB
- `todo-nodejs-mongo-aca` - Same, with Container Apps
- `todo-nodejs-mongo-swa-func` - Static Web Apps + Functions

**Python:**
- `todo-python-mongo` - FastAPI + React + MongoDB
- `todo-python-mongo-aca` - Same, with Container Apps

**.NET/C#:**
- `todo-csharp-cosmos-sql` - ASP.NET Core + Cosmos DB
- `todo-csharp-sql` - ASP.NET Core + SQL Database

**Java:**
- `todo-java-mongo-aca` - Spring Boot + MongoDB + Container Apps

**Starter Templates:**
- `azd-starter-bicep` - Minimal Bicep template
- `azd-starter-terraform` - Minimal Terraform template

### Creating Custom Templates

#### Step 1: Project Structure

```
my-template/
├── azure.yaml
├── infra/
│   ├── main.bicep
│   └── main.parameters.json
├── src/
│   └── app/
├── .devcontainer/
│   └── devcontainer.json
└── README.md
```

#### Step 2: Define azure.yaml

```yaml
name: my-template
metadata:
  template: my-org/my-template@1.0.0
  description: "Custom template description"

services:
  app:
    language: js
    host: containerapp
    project: ./src/app
    docker:
      path: ./Dockerfile
      context: ./src/app
```

#### Step 3: Infrastructure

Create Bicep or Terraform templates in `infra/`.

#### Step 4: Test Locally

```bash
azd init --template .
azd up
```

#### Step 5: Publish

**GitHub:**
1. Create GitHub repository
2. Push template code
3. Add topic: `azd-template`
4. Create README with usage instructions

**Users can install:**
```bash
azd init --template https://github.com/my-org/my-template
```

### Template Best Practices

**1. Clear README:**
- Prerequisites
- Architecture diagram
- Deployment instructions
- Customization guide

**2. Parameterize infrastructure:**
- Use variables for SKUs, sizes
- Allow region selection
- Support multi-environment

**3. Include .devcontainer:**
- Consistent dev environment
- All dependencies pre-installed
- Works in Codespaces

**4. Add deployment hooks:**
- Database migrations
- Cache warming
- Health checks

**5. Document outputs:**
- Explain each output variable
- Show how to use in application

---

## Deployment Targets

### Azure App Service

**When to use:**
- Web applications
- REST APIs
- Simple deployment needs
- Don't need containers

**Configuration:**
```yaml
services:
  web:
    language: js
    host: appservice
    project: ./src/web
```

**Infrastructure (Bicep):**
```bicep
resource appService 'Microsoft.Web/sites@2022-03-01' = {
  name: 'app-${environmentName}'
  location: location
  properties: {
    serverFarmId: appServicePlan.id
    siteConfig: {
      linuxFxVersion: 'NODE|18-lts'
      appSettings: [
        { name: 'PORT', value: '8080' }
      ]
    }
  }
}
```

**Features:**
- Managed runtime
- Auto-scaling
- Deployment slots
- Built-in authentication

### Azure Container Apps

**When to use:**
- Microservices
- Event-driven apps
- Need scaling to zero
- Kubernetes-like features without complexity

**Configuration:**
```yaml
services:
  api:
    language: python
    host: containerapp
    project: ./src/api
    docker:
      path: ./Dockerfile
      context: ./src/api
    config:
      exposedPort: 8000
      minReplicas: 0  # Scale to zero
      maxReplicas: 10
```

**Infrastructure (Bicep):**
```bicep
resource containerApp 'Microsoft.App/containerApps@2022-03-01' = {
  name: 'ca-${environmentName}'
  location: location
  properties: {
    managedEnvironmentId: containerAppsEnvironment.id
    configuration: {
      ingress: {
        external: true
        targetPort: 8000
      }
    }
    template: {
      containers: [{
        name: 'api'
        image: '<registry>/<image>:<tag>'
        resources: {
          cpu: json('0.5')
          memory: '1Gi'
        }
      }]
      scale: {
        minReplicas: 0
        maxReplicas: 10
      }
    }
  }
}
```

**Features:**
- Serverless containers
- Scale to zero
- KEDA-based autoscaling
- Dapr integration
- Traffic splitting

### Azure Functions

**When to use:**
- Event-driven compute
- Scheduled jobs
- Serverless APIs
- Pay per execution

**Configuration:**
```yaml
services:
  functions:
    language: py
    host: function
    project: ./src/functions
```

**Infrastructure (Bicep):**
```bicep
resource functionApp 'Microsoft.Web/sites@2022-03-01' = {
  name: 'func-${environmentName}'
  location: location
  kind: 'functionapp,linux'
  properties: {
    serverFarmId: appServicePlan.id
    siteConfig: {
      linuxFxVersion: 'Python|3.9'
      appSettings: [
        { name: 'AzureWebJobsStorage', value: storageConnectionString }
        { name: 'FUNCTIONS_WORKER_RUNTIME', value: 'python' }
        { name: 'FUNCTIONS_EXTENSION_VERSION', value: '~4' }
      ]
    }
  }
}
```

**Triggers:**
- HTTP
- Timer
- Queue
- Event Grid
- Cosmos DB
- Blob Storage

### Azure Kubernetes Service (AKS)

**When to use:**
- Complex microservices
- Need full Kubernetes control
- Advanced networking requirements
- Stateful applications

**Configuration:**
```yaml
services:
  app:
    language: go
    host: aks
    project: ./src/app
    docker:
      path: ./Dockerfile
```

**Infrastructure (Bicep):**
```bicep
resource aksCluster 'Microsoft.ContainerService/managedClusters@2022-09-01' = {
  name: 'aks-${environmentName}'
  location: location
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    dnsPrefix: 'aks-${environmentName}'
    agentPoolProfiles: [{
      name: 'agentpool'
      count: 3
      vmSize: 'Standard_D2s_v3'
      mode: 'System'
    }]
    networkProfile: {
      networkPlugin: 'azure'
      loadBalancerSku: 'standard'
    }
  }
}
```

**Features:**
- Full Kubernetes API
- Node pools
- Virtual nodes
- Advanced networking
- Private clusters

### Azure Static Web Apps

**When to use:**
- JAMstack applications
- Static frontends (React, Vue, Angular)
- Serverless APIs (Functions)
- Global CDN distribution

**Configuration:**
```yaml
services:
  web:
    language: js
    host: staticwebapp
    project: ./src/web
    dist: ./build  # Build output directory
```

**Infrastructure (Bicep):**
```bicep
resource staticWebApp 'Microsoft.Web/staticSites@2022-03-01' = {
  name: 'swa-${environmentName}'
  location: location
  sku: {
    name: 'Standard'
    tier: 'Standard'
  }
  properties: {
    repositoryUrl: repositoryUrl
    branch: branch
    buildProperties: {
      appLocation: '/src/web'
      apiLocation: '/src/api'
      outputLocation: 'build'
    }
  }
}
```

**Features:**
- Global CDN
- Free SSL certificates
- Built-in authentication
- Staging environments
- Integrated API (Functions)

---

## Advanced Topics

### CI/CD Integration

#### GitHub Actions

**Setup:**
```bash
azd pipeline config --provider github
```

**Creates `.github/workflows/azure-dev.yml`:**
```yaml
name: Azure Dev

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3

      - name: Install azd
        uses: Azure/setup-azd@v0.1.0

      - name: Log in with Azure (Federated Identity)
        uses: azure/login@v1
        with:
          client-id: ${{ secrets.AZURE_CLIENT_ID }}
          tenant-id: ${{ secrets.AZURE_TENANT_ID }}
          subscription-id: ${{ secrets.AZURE_SUBSCRIPTION_ID }}

      - name: Azure Dev Provision
        run: azd provision --no-prompt
        env:
          AZURE_ENV_NAME: ${{ secrets.AZURE_ENV_NAME }}
          AZURE_LOCATION: ${{ secrets.AZURE_LOCATION }}

      - name: Azure Dev Deploy
        run: azd deploy --no-prompt
```

**Secrets configured:**
- `AZURE_CLIENT_ID` - Service principal client ID
- `AZURE_TENANT_ID` - Azure AD tenant ID
- `AZURE_SUBSCRIPTION_ID` - Target subscription
- `AZURE_ENV_NAME` - Environment name
- `AZURE_LOCATION` - Azure region

#### Azure DevOps

**Setup:**
```bash
azd pipeline config --provider azdo
```

**Creates `azure-pipelines.yml`:**
```yaml
trigger:
  - main

pool:
  vmImage: ubuntu-latest

steps:
  - task: AzureCLI@2
    displayName: Install azd
    inputs:
      azureSubscription: '$(AZURE_SERVICE_CONNECTION)'
      scriptType: bash
      scriptLocation: inlineScript
      inlineScript: |
        curl -fsSL https://aka.ms/install-azd.sh | bash

  - task: AzureCLI@2
    displayName: Provision Infrastructure
    inputs:
      azureSubscription: '$(AZURE_SERVICE_CONNECTION)'
      scriptType: bash
      scriptLocation: inlineScript
      inlineScript: |
        azd provision --no-prompt
    env:
      AZURE_ENV_NAME: $(AZURE_ENV_NAME)
      AZURE_LOCATION: $(AZURE_LOCATION)

  - task: AzureCLI@2
    displayName: Deploy Application
    inputs:
      azureSubscription: '$(AZURE_SERVICE_CONNECTION)'
      scriptType: bash
      scriptLocation: inlineScript
      inlineScript: |
        azd deploy --no-prompt
```

**Variables configured:**
- `AZURE_ENV_NAME` - Environment name
- `AZURE_LOCATION` - Azure region

### Multi-Environment Workflows

**Strategy:**
- `dev` - Continuous deployment from feature branches
- `staging` - Manual promotion from dev
- `prod` - Manual deployment with approval

**GitHub Actions example:**
```yaml
name: Multi-Environment Deploy

on:
  workflow_dispatch:
    inputs:
      environment:
        description: 'Environment to deploy'
        required: true
        type: choice
        options:
          - dev
          - staging
          - prod

jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: ${{ github.event.inputs.environment }}

    steps:
      - uses: actions/checkout@v3

      - name: Install azd
        uses: Azure/setup-azd@v0.1.0

      - name: Azure Login
        uses: azure/login@v1
        with:
          creds: ${{ secrets[format('AZURE_CREDENTIALS_{0}', github.event.inputs.environment)] }}

      - name: Deploy
        run: azd up --no-prompt --environment ${{ github.event.inputs.environment }}
```

### Remote Environments

**Development on remote machines:**

**SSH:**
```bash
# On remote machine
ssh dev-box.azure.com
azd auth login
azd up
```

**VS Code Remote SSH:**
1. Install Remote-SSH extension
2. Connect to remote host
3. Open terminal
4. Run azd commands

**Cloud Shell:**
```bash
# In Azure Portal Cloud Shell
curl -fsSL https://aka.ms/install-azd.sh | bash
azd auth login  # Uses Cloud Shell authentication
azd up
```

**GitHub Codespaces:**
- azd works out of the box
- Preinstalled in many Dev Container images
- Authentication via browser or device code

### Extensibility

#### Custom Hooks

**Database migrations:**
```yaml
hooks:
  postProvision:
    run: |
      export DATABASE_URL=$(azd env get-values | grep DATABASE_URL | cut -d'=' -f2)
      npm run db:migrate
    shell: bash
```

**Multi-step deployments:**
```yaml
hooks:
  preDeploy:
    run: |
      npm run build
      npm run test
      npm run lint
    shell: sh

  postDeploy:
    run: |
      npm run db:migrate
      npm run cache:warm
      curl -f https://${WEB_URI}/health || exit 1
    shell: sh
```

**Conditional execution:**
```yaml
hooks:
  postDeploy:
    run: |
      if [ "$AZURE_ENV_NAME" = "prod" ]; then
        npm run cache:warm
        npm run send:deployment-notification
      fi
    shell: bash
```

---

## Debugging & Troubleshooting

### Debug Mode

**Enable detailed logging:**
```bash
azd up --debug
```

**Output includes:**
- HTTP requests to Azure
- Infrastructure deployment details
- Service deployment logs
- Hook execution output

### Common Errors

#### Authentication Failures

**Error:** "not logged in"
**Solution:**
```bash
azd auth login
```

**Error:** "subscription not found"
**Solution:**
```bash
az account list --output table
azd env set AZURE_SUBSCRIPTION_ID <correct-id>
```

#### Provisioning Failures

**Error:** "ResourceNotFound"
**Cause:** Referencing non-existent resource
**Solution:**
- Check resource names in Bicep/Terraform
- Verify dependencies between resources
- Ensure resources created in correct order

**Error:** "QuotaExceeded"
**Cause:** Subscription limits reached
**Solution:**
- Try different Azure region
- Request quota increase
- Use smaller/fewer resources

**Error:** "InvalidTemplateDeployment"
**Cause:** Bicep/Terraform syntax error
**Solution:**
```bash
# Validate Bicep
cd infra && az bicep build --file main.bicep

# Validate Terraform
cd infra && terraform validate
```

#### Deployment Failures

**Error:** "Docker build failed"
**Cause:** Application build errors
**Solution:**
- Test Docker build locally: `docker build -t test .`
- Check Dockerfile syntax
- Verify all dependencies available

**Error:** "Application failed to start"
**Cause:** Runtime errors in deployed app
**Solution:**
```bash
# View application logs
azd monitor --logs

# Check environment variables
azd env get-values
```

### Diagnostic Commands

**View service status:**
```bash
azd show
```

**Test connectivity:**
```bash
curl -I $(azd show --output json | jq -r '.services.web.endpoint')
```

**View infrastructure state:**
```bash
# Bicep
az deployment group show --resource-group <rg-name> --name <deployment-name>

# Terraform
cd infra && terraform show
```

**Refresh environment:**
```bash
azd env refresh
```

### Getting Help

**Official documentation:**
- [Troubleshooting Guide](https://learn.microsoft.com/azure/developer/azure-developer-cli/troubleshoot)
- [FAQ](https://learn.microsoft.com/azure/developer/azure-developer-cli/faq)

**Community:**
- [GitHub Issues](https://github.com/Azure/azure-dev/issues)
- [GitHub Discussions](https://github.com/Azure/azure-dev/discussions)
- [Stack Overflow (tag: azure-dev-cli)](https://stackoverflow.com/questions/tagged/azure-dev-cli)

**Create issue:**
```bash
# Gather diagnostic information
azd version
azd up --debug > debug.log 2>&1

# Create issue at:
# https://github.com/Azure/azure-dev/issues/new/choose
```

---

## Resources

### Official Documentation

- [Azure Developer CLI Docs](https://learn.microsoft.com/azure/developer/azure-developer-cli/)
- [Command Reference](https://learn.microsoft.com/azure/developer/azure-developer-cli/reference)
- [azure.yaml Schema](https://learn.microsoft.com/azure/developer/azure-developer-cli/azd-schema)

### Learning

- [Microsoft Learn: Azure Developer CLI](https://learn.microsoft.com/training/paths/azure-developer-cli)
- [Build Your First azd Template](https://learn.microsoft.com/training/modules/build-first-azd-template/)

### Community

- [Awesome azd](https://azure.github.io/awesome-azd/) - Template gallery
- [GitHub Discussions](https://github.com/Azure/azure-dev/discussions)
- [YouTube: Azure Developer CLI](https://www.youtube.com/results?search_query=azure+developer+cli)

### Tools

- [VS Code Extension](https://marketplace.visualstudio.com/items?itemName=ms-azuretools.azure-dev)
- [Azure CLI](https://learn.microsoft.com/cli/azure/)
- [Bicep](https://learn.microsoft.com/azure/azure-resource-manager/bicep/)
- [Terraform](https://www.terraform.io/)

### Templates

Browse templates:
- [Official Gallery](https://azure.github.io/awesome-azd/)
- [GitHub Topic: azd-templates](https://github.com/topics/azd-templates)

Create templates:
- [Template Guidelines](https://github.com/Azure/awesome-azd/blob/main/docs/contribute.md)
- [Starter Templates](https://github.com/Azure-Samples?q=azd-starter)

---

*This comprehensive guide is part of the azd-maxxing Claude Code plugin. For more resources, see [azd-links.md](../azd-links.md) and [getting-started.md](./getting-started.md).*
