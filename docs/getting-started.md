# Getting Started with Azure Developer CLI

A beginner-friendly guide to deploying your first application to Azure using the Azure Developer CLI (azd).

## Table of Contents

- [What is azd?](#what-is-azd)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Your First Deployment](#your-first-deployment)
- [Understanding the Project Structure](#understanding-the-project-structure)
- [Common Workflows](#common-workflows)
- [Next Steps](#next-steps)

---

## What is azd?

The **Azure Developer CLI (azd)** is a developer-centric command-line tool that makes it easy to build and deploy applications on Azure. Think of it as a workflow accelerator that handles both your application code and the Azure infrastructure needed to run it.

### Key Benefits

**For Beginners:**
- Get from code to cloud in minutes with a single command
- No need to learn complex Azure portal navigation
- Pre-built templates demonstrate best practices
- Consistent deployment experience across projects

**For Teams:**
- Standardized project structure and deployment workflows
- Infrastructure as Code (Bicep or Terraform) included
- Easy environment management (dev, staging, production)
- CI/CD integration built-in

### How azd Differs from Azure CLI

| Feature | Azure CLI (`az`) | Azure Developer CLI (`azd`) |
|---------|------------------|------------------------------|
| **Purpose** | Manage individual Azure resources | Deploy entire applications |
| **Scope** | Resource-level operations | Application + infrastructure together |
| **Workflow** | Imperative commands | Declarative templates |
| **Level** | Low-level resource management | High-level application deployment |
| **Use Case** | Administrative tasks, scripting | Application development lifecycle |

Think of it this way: Azure CLI (`az`) is like having direct access to Azure's API—you control every detail. Azure Developer CLI (`azd`) is like using a smart assistant that knows how to deploy your entire application following best practices.

---

## Prerequisites

Before you begin, ensure you have:

### 1. Azure Account

You need an active Azure subscription. If you don't have one:
- [Create a free Azure account](https://azure.microsoft.com/pricing/purchase-options/azure-account)
- Free tier includes $200 credit for 30 days
- Many services have always-free tiers

### 2. Development Tools

Depending on the template you choose, you may need:

**For Node.js templates:**
- [Node.js 18 LTS or later](https://nodejs.org/)

**For Python templates:**
- [Python 3.8 or later](https://www.python.org/downloads/)

**For .NET templates:**
- [.NET 6.0 SDK or later](https://dotnet.microsoft.com/download)

**For Java templates:**
- [OpenJDK 17 or later](https://learn.microsoft.com/java/openjdk/download#openjdk-17)

**For container-based templates:**
- [Docker Desktop](https://docs.docker.com/get-docker/)

### 3. Optional: Code Editor

- [Visual Studio Code](https://code.visualstudio.com/) (recommended)
  - Install the [Azure Developer CLI extension](https://marketplace.visualstudio.com/items?itemName=ms-azuretools.azure-dev)

---

## Installation

### Windows

**Option 1: PowerShell (Recommended)**
```powershell
powershell -ex AllSigned -c "Invoke-RestMethod 'https://aka.ms/install-azd.ps1' | Invoke-Expression"
```

**Option 2: winget**
```powershell
winget install microsoft.azd
```

**Option 3: Chocolatey**
```powershell
choco install azd
```

### macOS

**Option 1: Homebrew (Recommended)**
```bash
brew tap azure/azd && brew install azd
```

**Option 2: Install Script**
```bash
curl -fsSL https://aka.ms/install-azd.sh | bash
```

### Linux

**Install Script**
```bash
curl -fsSL https://aka.ms/install-azd.sh | bash
```

**Note:** The script will automatically restart your shell or instruct you to do so.

### Verify Installation

After installation, verify azd is working:

```bash
azd version
```

You should see output like:
```
azd version 1.x.x (commit xxxxxx)
```

---

## Your First Deployment

Let's deploy a simple Node.js + MongoDB application to Azure. This walkthrough takes about 10 minutes and will provision real Azure resources.

### Step 1: Authenticate

First, login to your Azure account:

```bash
azd auth login
```

**What happens:**
- Your default browser opens with Azure login
- Sign in with your Azure account credentials
- Authorization completes automatically
- You'll see "Logged in successfully" in your terminal

**Troubleshooting:**
- If the browser doesn't open, use: `azd auth login --use-device-code`
- You'll get a code to enter at https://microsoft.com/devicelogin

### Step 2: Initialize from Template

Create a new directory and initialize from a template:

```bash
# Create and enter a new directory
mkdir my-first-azd-app
cd my-first-azd-app

# Initialize from the Node.js + MongoDB template
azd init --template todo-nodejs-mongo
```

**What happens:**
- azd downloads the template (takes 10-30 seconds)
- You'll be prompted for an environment name (e.g., "dev", "test", "prod")
  - Enter: `dev` (or any name you prefer)
  - This creates isolated Azure resources for this environment

**What was created:**
```
my-first-azd-app/
├── azure.yaml          # azd project configuration
├── infra/              # Infrastructure as Code (Bicep files)
│   ├── main.bicep     # Main infrastructure template
│   └── ...
├── src/                # Application source code
│   ├── api/           # Backend API
│   └── web/           # Frontend web app
└── .azure/            # Environment state (don't commit to git)
    └── dev/
```

### Step 3: Deploy with azd up

Deploy the entire application with a single command:

```bash
azd up
```

**What happens (this takes 5-10 minutes):**

1. **Package Build** (1 min)
   - Application code is built
   - Dependencies are installed

2. **Infrastructure Provisioning** (3-5 min)
   - Azure resources are created:
     - Resource Group
     - App Service Plan
     - App Service (for API)
     - App Service (for Web)
     - Azure Cosmos DB (MongoDB API)
   - You'll see progress in real-time

3. **Application Deployment** (2-3 min)
   - Built application is deployed to App Service
   - Environment variables are configured
   - Database connection strings are set

4. **Output**
   ```
   SUCCESS: Your application was deployed to Azure!

   Endpoints:
     Web App: https://web-xxxxx.azurewebsites.net
     API: https://api-xxxxx.azurewebsites.net

   You can view the resources created under the resource group rg-dev-xxxxx in Azure Portal:
   https://portal.azure.com/#@/resource/subscriptions/xxx/resourceGroups/rg-dev-xxxxx
   ```

### Step 4: Explore Your Deployment

**Open the web app:**
- Click the Web App URL from the output
- You should see a working To-Do application
- Try adding, completing, and deleting tasks
- The app is fully functional, backed by MongoDB

**View Azure resources:**
- Visit the Azure Portal link from the output
- Explore the resources that were created:
  - App Services running your code
  - Cosmos DB database storing your data
  - App Service Plans managing compute

**Check deployment details:**
```bash
azd show
```

Output shows:
- Service endpoints
- Resource locations
- Environment name
- Subscription ID

### Step 5: Clean Up

When you're done experimenting, delete all Azure resources:

```bash
azd down
```

**What happens:**
- You'll be asked to confirm deletion
- All Azure resources are removed
- You're no longer billed for these resources
- The local project files remain (you can deploy again later)

**Important:** Deletion is permanent. Make sure you've saved any data you need.

---

## Understanding the Project Structure

Let's break down what azd created and what each part does.

### azure.yaml - Project Configuration

The `azure.yaml` file is the heart of your azd project:

```yaml
name: todo-nodejs-mongo

services:
  web:
    language: js
    host: appservice
    project: ./src/web

  api:
    language: js
    host: appservice
    project: ./src/api
```

**What this defines:**
- **Project name:** Used for naming Azure resources
- **Services:** The deployable components
  - **web:** Frontend React application
    - **language:** JavaScript/Node.js
    - **host:** Azure App Service
    - **project:** Path to source code
  - **api:** Backend Express API
    - Similar configuration

Think of each service as a microservice that gets its own Azure resource.

### infra/ - Infrastructure as Code

The `infra/` directory contains Bicep files that define your Azure infrastructure:

```
infra/
├── main.bicep              # Entry point - orchestrates resources
├── main.parameters.json    # Configuration values
├── resources.bicep         # Resource definitions
└── modules/                # Reusable components
    ├── appservice.bicep
    └── cosmos.bicep
```

**Key concepts:**
- **Bicep:** Azure's domain-specific language for infrastructure
  - Declarative: you specify what you want, not how to create it
  - Type-safe: catches errors before deployment
  - Azure-native: deeply integrated with Azure

- **What gets created:**
  ```bicep
  // Example from main.bicep (simplified)
  module web './modules/appservice.bicep' = {
    name: 'web-app'
    params: {
      name: '${environmentName}-web'
      location: location
    }
  }
  ```

**When infrastructure changes:**
```bash
azd provision  # Update infrastructure only (faster than `azd up`)
```

### .azure/ - Environment State

The `.azure/` directory stores environment-specific configuration:

```
.azure/
└── dev/
    ├── .env              # Environment variables
    ├── config.json       # Environment metadata
    └── ...               # State files
```

**What's in .env:**
```bash
AZURE_ENV_NAME="dev"
AZURE_LOCATION="eastus2"
AZURE_SUBSCRIPTION_ID="xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
AZURE_RESOURCE_GROUP="rg-dev-xxxxx"

# Infrastructure outputs (added after provisioning)
WEB_URI="https://web-xxxxx.azurewebsites.net"
API_URI="https://api-xxxxx.azurewebsites.net"
COSMOS_ENDPOINT="https://cosmos-xxxxx.documents.azure.com"
```

**Important:**
- `.azure/` is in `.gitignore` by default
- Contains sensitive information and state
- Each environment (dev, staging, prod) has its own directory

### src/ - Application Code

Your actual application code lives here:

```
src/
├── api/                # Backend
│   ├── src/
│   ├── package.json
│   └── Dockerfile      # Optional: for containerized deployments
└── web/                # Frontend
    ├── src/
    ├── package.json
    └── Dockerfile
```

**How it deploys:**
1. azd builds your application (runs `npm install`, `npm build`, etc.)
2. Creates deployment package
3. Uploads to Azure App Service
4. App Service runs your application

---

## Common Workflows

Now that you've done your first deployment, here are the most common day-to-day operations:

### Make Code Changes → Deploy

**Scenario:** You updated your application code and want to deploy changes.

```bash
# Make changes to src/web/src/App.tsx or src/api/src/app.js

# Deploy only the application (skips infrastructure)
azd deploy
```

**Why faster than `azd up`?**
- Skips infrastructure provisioning (already exists)
- Only rebuilds and redeploys changed code
- Typical deploy time: 2-3 minutes vs 5-10 minutes

**Deploy a specific service:**
```bash
azd deploy web   # Deploy only the web frontend
azd deploy api   # Deploy only the API backend
```

### Update Infrastructure → Provision

**Scenario:** You modified Bicep files in `infra/` directory.

```bash
# Make changes to infra/main.bicep

# Update infrastructure only (doesn't redeploy app)
azd provision
```

**Common infrastructure changes:**
- Add a new Azure service (Redis cache, Storage account)
- Change SKU/tier (scale up or down)
- Update networking configuration
- Add environment variables

**Preview changes first:**
```bash
azd provision --preview  # Shows what will change without applying
```

### Switch Environments

**Scenario:** You have dev, staging, and production environments.

**Create new environment:**
```bash
azd env new staging
```

You'll be prompted for:
- Azure subscription (can be same or different)
- Azure location (region)

**List environments:**
```bash
azd env list
```

Output:
```
dev (current)
staging
prod
```

**Switch environment:**
```bash
azd env select staging
```

Now all `azd` commands operate on the staging environment.

**Deploy to staging:**
```bash
azd up  # Provisions and deploys to staging
```

**Typical workflow:**
```bash
# Develop and test in dev
azd env select dev
azd deploy

# Promote to staging for QA
azd env select staging
azd up

# Deploy to production after approval
azd env select prod
azd up
```

### Set Environment Variables

**Scenario:** Your app needs configuration values or secrets.

```bash
azd env set DATABASE_NAME myapp-db
azd env set LOG_LEVEL debug
azd env set API_KEY secret123
```

**View all variables:**
```bash
azd env get-values
```

**These variables are:**
- Available as environment variables in your application
- Stored in `.azure/<env>/.env`
- Environment-specific (dev can have different values than prod)

**Use in application code:**
```javascript
// Node.js example
const dbName = process.env.DATABASE_NAME;
const logLevel = process.env.LOG_LEVEL;
```

### Monitor Your Application

**View service endpoints:**
```bash
azd show
```

**Open monitoring dashboard:**
```bash
azd monitor
```

Opens Application Insights with:
- Request rates and response times
- Failure rates
- Dependencies
- Live metrics

**View logs:**
```bash
azd monitor --logs
```

### Delete Resources

**Remove all Azure resources:**
```bash
azd down
```

**What gets deleted:**
- All Azure resources (App Services, databases, etc.)
- Resource Group (if empty)

**What remains:**
- Local project files
- `.azure/` configuration (can redeploy later)

**Force delete without confirmation:**
```bash
azd down --force
```

---

## Next Steps

Congratulations! You've successfully:
- ✅ Installed azd
- ✅ Deployed your first application to Azure
- ✅ Understood the project structure
- ✅ Learned common workflows

### Continue Learning

**1. Explore More Templates**

Browse the **[Template Repository](template-repository.md)** for detailed information on 30+ templates:
- Node.js, Python (Django/FastAPI/Flask), .NET, Java
- Template selection guide by language, database, hosting
- Quick start commands and customization tips

Or browse the online [template gallery](https://azure.github.io/awesome-azd/).

**2. Choose Your Language Guide**

See **[Language-Specific Guides](language-guides.md)** for detailed guidance:
- Node.js, Python (with uv), .NET, Java, Containers
- Installation, deployment, and workflows
- Language-specific troubleshooting

**3. Troubleshooting Help**

If you encounter issues, see the **[Troubleshooting Guide](troubleshooting.md)**:
- Installation, authentication, and deployment errors
- Debug mode and diagnostic commands
- Links to GitHub Discussions and official support

**4. Read the Comprehensive Guide**

For deeper understanding, see **[Comprehensive Guide](comprehensive-guide.md)**:
- Complete azure.yaml schema reference
- All azd commands explained
- Advanced topics (CI/CD, custom templates)
- Infrastructure as Code deep-dive

**5. Create Your Own Template**

Start with a starter template:
```bash
azd init --template azd-starter-bicep  # Bicep template
azd init --template azd-starter-terraform  # Terraform template
```

Or convert your existing application:
- Follow the [Make Your Project azd-Compatible](https://learn.microsoft.com/azure/developer/azure-developer-cli/make-azd-compatible) guide

**6. Join the Community**

- [GitHub Discussions](https://github.com/Azure/azure-dev/discussions) - Ask questions, share projects
- [Awesome azd](https://azure.github.io/awesome-azd/) - Community templates
- [Microsoft Learn](https://learn.microsoft.com/training/paths/azure-developer-cli) - Official training path

### Common Next Questions

**Q: How much does this cost?**
- Depends on services and tiers used
- Most templates use low-cost development tiers
- Free tier available for many services
- Use `azd down` when not in use to avoid charges

**Q: Can I use my existing Azure resources?**
- Yes, but requires custom template development
- See [Import existing resources](https://learn.microsoft.com/azure/developer/azure-developer-cli/make-azd-compatible)

**Q: Can I customize the infrastructure?**
- Yes, edit Bicep/Terraform files in `infra/`
- Full control over Azure resources
- See comprehensive guide for Bicep/Terraform details

**Q: How do I deploy from CI/CD?**
- azd works in GitHub Actions and Azure DevOps
- Use service principal authentication
- See [CI/CD integration guide](https://learn.microsoft.com/azure/developer/azure-developer-cli/azd-pipeline)

---

## Troubleshooting

### Common Issues

**"azd: command not found"**
- Installation didn't complete or shell not restarted
- Solution: Restart terminal or run install script again

**"not logged in, run azd auth login"**
- Authentication expired or not completed
- Solution: `azd auth login`

**"subscription not found"**
- Subscription ID incorrect or no access
- Solution: `az account list` to find correct subscription
- Set with: `azd env set AZURE_SUBSCRIPTION_ID <id>`

**Deployment fails with quota errors**
- Subscription limits reached
- Solution: Try different Azure region or request quota increase

**Template initialization fails**
- Network issues or GitHub rate limits
- Solution: Try again or use `--template <github-url>` with full path

### Get Help

**Check debug output:**
```bash
azd up --debug  # Shows detailed execution logs
```

**Search documentation:**
- [Troubleshooting Guide](https://learn.microsoft.com/azure/developer/azure-developer-cli/troubleshoot)
- [FAQ](https://learn.microsoft.com/azure/developer/azure-developer-cli/faq)

**Ask the community:**
- [GitHub Issues](https://github.com/Azure/azure-dev/issues)
- [GitHub Discussions](https://github.com/Azure/azure-dev/discussions)

---

## Summary

You've learned how to:
- Install and authenticate azd
- Deploy applications to Azure in minutes
- Understand azd project structure
- Use common workflows for development
- Manage multiple environments

**Remember the key commands:**
```bash
azd auth login   # Authenticate
azd init         # Initialize project
azd up           # Provision + deploy everything
azd deploy       # Deploy code only
azd provision    # Update infrastructure only
azd down         # Delete resources
```

**Next:** Read the [Comprehensive Guide](./comprehensive-guide.md) for deep technical details.

---

*This guide is part of the azd-maxxing Claude Code plugin. For more azd resources, see [azd-links.md](../azd-links.md).*
