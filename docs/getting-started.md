# Getting Started with Azure Developer CLI

A comprehensive guide to deploying applications to Azure using the Azure Developer CLI (azd), including language-specific guidance for Node.js, Python, .NET, Java, and container-based deployments.

## Table of Contents

### Part 1: Introduction
- [What is azd?](#what-is-azd)
- [Prerequisites](#prerequisites)
- [Installation](#installation)

### Part 2: Your First Deployment
- [Step 1: Authenticate](#step-1-authenticate)
- [Step 2: Initialize from Template](#step-2-initialize-from-template)
- [Step 3: Deploy with azd up](#step-3-deploy-with-azd-up)
- [Step 4: Explore Your Deployment](#step-4-explore-your-deployment)
- [Step 5: Clean Up](#step-5-clean-up)

### Part 3: Understanding the Project Structure
- [azure.yaml - Project Configuration](#azureyaml---project-configuration)
- [infra/ - Infrastructure as Code](#infra---infrastructure-as-code)
- [.azure/ - Environment State](#azure---environment-state)
- [src/ - Application Code](#src---application-code)

### Part 4: Language-Specific Guides
- [Overview & Language Comparison](#language-overview--comparison)
- [Node.js Guide](#nodejs-guide)
- [Python Guide](#python-guide)
- [.NET Guide](#net-guide)
- [Java Guide](#java-guide)
- [Container-Based Guide](#container-based-guide)

### Part 5: Common Workflows
- [Make Code Changes → Deploy](#make-code-changes--deploy)
- [Update Infrastructure → Provision](#update-infrastructure--provision)
- [Switch Environments](#switch-environments)
- [Set Environment Variables](#set-environment-variables)
- [Monitor Your Application](#monitor-your-application)
- [Delete Resources](#delete-resources)

### Part 6: Next Steps & Resources
- [Continue Learning](#continue-learning)
- [Common Next Questions](#common-next-questions)
- [Troubleshooting](#troubleshooting)
- [Summary](#summary)

---

# Part 1: Introduction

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

Basic requirement for azd itself:
- **Azure Developer CLI (azd)** - See [Installation](#installation) section below

Language-specific requirements depend on your chosen template. See [Part 4: Language-Specific Guides](#part-4-language-specific-guides) for detailed prerequisites:
- **[Node.js](#nodejs-guide)** - Node.js 18 LTS or later
- **[Python](#python-guide)** - Python 3.8+ and uv (recommended)
- **[.NET](#net-guide)** - .NET 6.0 SDK or later
- **[Java](#java-guide)** - OpenJDK 17 or later
- **[Containers](#container-based-guide)** - Docker Desktop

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

[↑ Back to Top](#table-of-contents)

---

# Part 2: Your First Deployment

Let's deploy a simple Node.js + MongoDB application to Azure. This walkthrough takes about 10 minutes and will provision real Azure resources.

## Step 1: Authenticate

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

## Step 2: Initialize from Template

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

## Step 3: Deploy with azd up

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

## Step 4: Explore Your Deployment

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

## Step 5: Clean Up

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

[↑ Back to Top](#table-of-contents)

---

# Part 3: Understanding the Project Structure

Let's break down what azd created and what each part does.

## azure.yaml - Project Configuration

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

## infra/ - Infrastructure as Code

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

## .azure/ - Environment State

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

## src/ - Application Code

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

[↑ Back to Top](#table-of-contents)

---

# Part 4: Language-Specific Guides

## Language Overview & Comparison

Azure Developer CLI (azd) supports multiple programming languages and deployment patterns. This section provides language-specific guidance for:

- **Prerequisites and installation**
- **Recommended templates**
- **Project structure**
- **Deployment options**
- **Common workflows**
- **Troubleshooting**

### Choosing the Right Language

| Language | Best For | Learning Curve | Ecosystem |
|----------|----------|----------------|-----------|
| **Node.js** | Full-stack web, real-time apps, APIs | Low-Medium | npm, Express, React |
| **Python** | Data science, ML, web apps, APIs | Low | pip/uv, Django, FastAPI, Flask |
| **.NET** | Enterprise apps, Windows services, APIs | Medium | NuGet, ASP.NET Core, Blazor |
| **Java** | Enterprise systems, Android, microservices | Medium-High | Maven/Gradle, Spring Boot |
| **Containers** | Polyglot apps, microservices, complex deps | Medium | Docker, Kubernetes |

### Common Patterns Across Languages

All azd projects share:
- **azure.yaml** - Project configuration
- **infra/** - Infrastructure as Code (Bicep or Terraform)
- **.azure/** - Environment state (local, not in git)
- **CI/CD** - GitHub Actions or Azure DevOps integration

---

## Node.js Guide

### Prerequisites

- **Node.js 18 LTS or later** - [Download](https://nodejs.org/)
- **npm** (included with Node.js) or **yarn**
- **Azure subscription** - [Create free account](https://azure.microsoft.com/free/)

### Installation

#### Windows

```powershell
# Download from nodejs.org or use winget
winget install OpenJS.NodeJS.LTS

# Verify installation
node --version
npm --version
```

#### macOS

```bash
# Using Homebrew
brew install node@18

# Verify installation
node --version
npm --version
```

#### Linux

```bash
# Using nvm (recommended)
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
nvm install 18
nvm use 18

# Verify installation
node --version
npm --version
```

### Recommended Template

**todo-nodejs-mongo** - Full-stack React + Express.js with MongoDB

```bash
# Initialize project
azd init --template todo-nodejs-mongo

# Deploy to Azure
azd up
```

**What you get:**
- React frontend (App Service)
- Express.js API backend (App Service)
- Azure Cosmos DB for MongoDB
- Application Insights monitoring

### Project Structure

```
todo-nodejs-mongo/
├── azure.yaml              # azd configuration
├── infra/                  # Bicep infrastructure
│   ├── main.bicep
│   └── modules/
├── src/
│   ├── web/               # React frontend
│   │   ├── package.json
│   │   ├── src/
│   │   └── public/
│   └── api/               # Express.js backend
│       ├── package.json
│       ├── src/
│       └── tests/
└── .github/workflows/     # CI/CD pipelines
```

**package.json Configuration:**

```json
{
  "name": "todo-api",
  "version": "1.0.0",
  "scripts": {
    "start": "node src/index.js",
    "dev": "nodemon src/index.js",
    "test": "jest"
  },
  "dependencies": {
    "express": "^4.18.0",
    "mongodb": "^5.0.0"
  }
}
```

### Build and Deploy Hooks

Configure in `azure.yaml`:

```yaml
services:
  web:
    language: js
    host: appservice
    project: ./src/web
    hooks:
      prepackage:
        run: npm install && npm run build
        shell: sh

  api:
    language: js
    host: appservice
    project: ./src/api
    hooks:
      prepackage:
        run: npm install
        shell: sh
```

### Deployment Options

#### App Service (Default)

```bash
# Deploy everything
azd up

# Deploy only code changes
azd deploy
```

**Advantages:**
- Simple configuration
- Automatic scaling
- Integrated monitoring

#### Container Apps

```bash
# Initialize with container template
azd init --template todo-nodejs-mongo-aca

azd up
```

**Advantages:**
- Custom runtime
- Better for microservices
- Auto-scaling based on load

#### Azure Kubernetes Service (AKS)

```bash
azd init --template todo-nodejs-mongo-aks
azd up
```

**Advantages:**
- Advanced orchestration
- Multi-container apps
- Custom networking

### Common Workflows

#### Local Development

```bash
# Install dependencies
cd src/api
npm install

# Run locally
npm run dev

# Run frontend
cd ../web
npm install
npm start
```

#### Environment Variables in Node.js

**Access variables:**

```javascript
// In your Node.js application
const port = process.env.PORT || 3000;
const dbConnectionString = process.env.COSMOS_CONNECTION_STRING;
const apiUrl = process.env.API_URL;

// With validation
if (!process.env.COSMOS_CONNECTION_STRING) {
  throw new Error('COSMOS_CONNECTION_STRING is required');
}
```

**Set variables:**

```bash
# Set for azd environment
azd env set API_KEY "your-secret-key"
azd env set DEBUG "true"

# View all variables
azd env get-values
```

#### Debugging Deployed Apps

```bash
# View live logs
az webapp log tail --name <app-name> --resource-group <rg-name>

# Enable remote debugging
az webapp config set --name <app-name> --resource-group <rg-name> \
  --remote-debugging-enabled true

# SSH into container
az webapp ssh --name <app-name> --resource-group <rg-name>
```

### Troubleshooting Node.js

#### Common Errors

**"Cannot find module"**

```bash
# Clear cache and reinstall
rm -rf node_modules package-lock.json
npm cache clean --force
npm install
```

**"Port already in use"**

```javascript
// Always use PORT env var for Azure
const port = process.env.PORT || 3000;
app.listen(port, () => console.log(`Server on port ${port}`));
```

**npm/yarn Issues**

```bash
# Use specific Node version
nvm use 18

# Check npm registry
npm config get registry

# Clear npm cache
npm cache clean --force
```

**Build failures in CI/CD:**

```yaml
# Ensure Node version in pipeline
- uses: actions/setup-node@v3
  with:
    node-version: '18'
```

[↑ Back to Top](#table-of-contents)

---

## Python Guide

### Prerequisites

- **Python 3.8 or later** - [Download](https://www.python.org/downloads/)
- **uv** (recommended) or **pip** - Fast Python package manager
- **Azure subscription** - [Create free account](https://azure.microsoft.com/free/)

### Installation

#### Install Python

**Windows:**

```powershell
# Using winget
winget install Python.Python.3.11

# Verify
python --version
```

**macOS:**

```bash
# Using Homebrew
brew install python@3.11

# Verify
python3 --version
```

**Linux:**

```bash
# Ubuntu/Debian
sudo apt update
sudo apt install python3.11 python3-pip

# Verify
python3 --version
```

#### Install uv (Recommended)

**Why uv?**
- 10-100x faster than pip
- Better dependency resolution
- Built-in virtual environment management
- Compatible with pip and requirements.txt

**Install uv:**

```bash
# Linux/macOS
curl -LsSf https://astral.sh/uv/install.sh | sh

# Windows (PowerShell)
irm https://astral.sh/uv/install.ps1 | iex

# Verify installation
uv --version
```

**Reference:** [uv Documentation](https://docs.astral.sh/uv/)

### Recommended Templates

#### For Basic Web Apps

**todo-python-mongo** - FastAPI with MongoDB

```bash
azd init --template todo-python-mongo
azd up
```

#### For Django Projects

**azure-django-postgres-flexible-appservice** - Full-featured Django

```bash
azd init --template azure-django-postgres-flexible-appservice
azd up
```

#### For Modern APIs

**azure-fastapi-postgres-flexible-aca** - FastAPI on Container Apps

```bash
azd init --template azure-fastapi-postgres-flexible-aca
azd up
```

#### For Lightweight Apps

**azure-flask-postgres-flexible-appservice** - Flask microframework

```bash
azd init --template azure-flask-postgres-flexible-appservice
azd up
```

### Project Structure

```
azure-fastapi-postgres-flexible-aca/
├── azure.yaml                   # azd configuration
├── infra/                       # Bicep infrastructure
├── src/
│   ├── requirements.txt         # Dependencies for deployment
│   ├── pyproject.toml          # Modern Python configuration (uv compatible)
│   ├── main.py                 # FastAPI application
│   ├── models.py               # Database models
│   └── tests/
└── .github/workflows/
```

**pyproject.toml Configuration (uv compatible):**

```toml
[project]
name = "todo-api"
version = "1.0.0"
requires-python = ">=3.8"
dependencies = [
    "fastapi>=0.100.0",
    "uvicorn[standard]>=0.23.0",
    "sqlalchemy>=2.0.0",
    "psycopg2-binary>=2.9.0"
]

[project.optional-dependencies]
dev = [
    "pytest>=7.4.0",
    "black>=23.7.0",
    "ruff>=0.0.280"
]

[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"
```

**requirements.txt for Deployment:**

Azure App Service still uses requirements.txt, so maintain both:

```txt
fastapi==0.100.0
uvicorn[standard]==0.23.0
sqlalchemy==2.0.0
psycopg2-binary==2.9.0
```

### Framework Selection

#### Django: Full-Featured Web Framework

**Best for:**
- Complex web applications
- Admin interfaces
- ORM with migrations
- Traditional server-rendered apps

**Example:**

```python
# Django settings
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': os.getenv('POSTGRES_DATABASE'),
        'USER': os.getenv('POSTGRES_USER'),
        'PASSWORD': os.getenv('POSTGRES_PASSWORD'),
        'HOST': os.getenv('POSTGRES_HOST'),
        'PORT': '5432',
    }
}
```

#### FastAPI: Modern Async API Framework

**Best for:**
- RESTful APIs
- High performance
- Async operations
- Auto-generated documentation

**Example:**

```python
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()

class Item(BaseModel):
    name: str
    description: str

@app.get("/")
async def root():
    return {"message": "Hello World"}

@app.post("/items/")
async def create_item(item: Item):
    return item
```

#### Flask: Lightweight Microframework

**Best for:**
- Small applications
- APIs
- Microservices
- Learning Python web development

**Example:**

```python
from flask import Flask, jsonify

app = Flask(__name__)

@app.route('/')
def hello():
    return jsonify(message="Hello World")

if __name__ == '__main__':
    # Always use PORT env var for Azure
    port = int(os.environ.get('PORT', 5000))
    app.run(host='0.0.0.0', port=port)
```

### Deployment Options

#### App Service Deployment

```bash
# Native Python deployment
azd up
```

**Advantages:**
- No Docker required
- Automatic scaling
- Easy configuration

#### Container Apps Deployment

```bash
# Use container template
azd init --template azure-fastapi-postgres-flexible-aca
azd up
```

**Advantages:**
- Custom runtime
- Better isolation
- Advanced scaling

### Common Workflows

#### Local Development with uv

**Create virtual environment:**

```bash
# Initialize uv project
uv venv

# Activate virtual environment
# Linux/macOS:
source .venv/bin/activate
# Windows:
.venv\Scripts\activate

# Install dependencies
uv pip install -r requirements.txt

# Or use uv sync with pyproject.toml
uv sync
```

**Run application:**

```bash
# FastAPI
uv run uvicorn main:app --reload

# Django
uv run python manage.py runserver

# Flask
uv run flask run
```

**Add dependencies:**

```bash
# Add package
uv pip install package-name

# Update requirements.txt
uv pip freeze > requirements.txt

# Or use pyproject.toml
uv add package-name
```

#### Environment Variables in Python

**Access variables:**

```python
import os

# Get environment variable
database_url = os.getenv('DATABASE_URL')
api_key = os.getenv('API_KEY')

# With default value
debug = os.getenv('DEBUG', 'False') == 'True'

# Required variable (raise error if missing)
secret = os.environ['SECRET_KEY']  # KeyError if not set
```

**Set variables:**

```bash
# For azd environment
azd env set DATABASE_URL "postgresql://..."
azd env set DEBUG "True"

# View all
azd env get-values
```

#### Database Migrations

**Django:**

```bash
# Create migrations
python manage.py makemigrations

# Apply migrations
python manage.py migrate

# Run migrations on Azure (use postdeploy hook)
```

**FastAPI/Flask with Alembic:**

```bash
# Initialize Alembic
alembic init alembic

# Create migration
alembic revision --autogenerate -m "Add users table"

# Apply migrations
alembic upgrade head
```

#### Syncing Dependencies with uv sync

**With pyproject.toml:**

```bash
# Install all dependencies (including dev)
uv sync

# Install only production dependencies
uv sync --no-dev

# Update dependencies
uv sync --upgrade
```

**Benefits:**
- Faster than pip
- Resolves dependencies efficiently
- Creates lockfile automatically

### Troubleshooting Python

#### uv Installation and Path Issues

```bash
# Verify uv is in PATH
which uv  # Linux/macOS
where uv  # Windows

# Add to PATH if needed (Linux/macOS)
export PATH="$HOME/.cargo/bin:$PATH"

# Add to PATH (Windows)
# Add %USERPROFILE%\.cargo\bin to System PATH
```

#### Virtual Environment Issues

```bash
# Remove and recreate venv
rm -rf .venv
uv venv
source .venv/bin/activate

# Verify correct Python
which python
python --version
```

#### Dependency Resolution with uv

```bash
# Clear uv cache
uv cache clean

# Reinstall dependencies
uv pip install --reinstall -r requirements.txt

# Verbose output
uv pip install -v -r requirements.txt
```

#### Startup Errors

**Port binding:**

```python
# Always use PORT environment variable
import os
port = int(os.environ.get('PORT', 8000))

# Uvicorn
uvicorn.run(app, host='0.0.0.0', port=port)

# Flask
app.run(host='0.0.0.0', port=port)
```

**Module not found:**

```bash
# Ensure all dependencies in requirements.txt
uv pip freeze > requirements.txt

# Check installed packages
uv pip list
```

**Python version mismatch:**

```bash
# Specify Python version in runtime.txt (App Service)
echo "python-3.11" > runtime.txt
```

[↑ Back to Top](#table-of-contents)

---

## .NET Guide

### Prerequisites

- **.NET 6.0 SDK or later** - [Download](https://dotnet.microsoft.com/download)
- **Visual Studio 2022** (optional but recommended) or **VS Code**
- **Azure subscription** - [Create free account](https://azure.microsoft.com/free/)

### Installation

#### Windows

```powershell
# Using winget
winget install Microsoft.DotNet.SDK.8

# Verify
dotnet --version
```

#### macOS

```bash
# Using Homebrew
brew install dotnet@8

# Verify
dotnet --version
```

#### Linux

```bash
# Ubuntu/Debian
wget https://dot.net/v1/dotnet-install.sh
chmod +x dotnet-install.sh
./dotnet-install.sh --channel 8.0

# Verify
dotnet --version
```

### Visual Studio vs VS Code

**Visual Studio (Windows/Mac):**
- Full IDE with debugging
- Built-in Azure integration
- Better for large projects
- Heavier resource usage

**VS Code:**
- Lightweight
- Cross-platform
- Extensible
- Requires C# extension

### Recommended Templates

**todo-csharp-cosmos-sql** - ASP.NET Core + Cosmos DB

```bash
azd init --template todo-csharp-cosmos-sql
azd up
```

**todo-csharp-sql** - ASP.NET Core + SQL Database

```bash
azd init --template todo-csharp-sql
azd up
```

### Project Structure

```
todo-csharp-sql/
├── azure.yaml
├── infra/
├── src/
│   ├── TodoApi.sln           # Solution file
│   ├── api/
│   │   ├── TodoApi.csproj   # Project file
│   │   ├── Program.cs
│   │   ├── Controllers/
│   │   ├── Models/
│   │   └── Data/
│   └── web/
│       └── ...
└── .github/workflows/
```

**.csproj Configuration:**

```xml
<Project Sdk="Microsoft.NET.Sdk.Web">
  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
  </PropertyGroup>

  <ItemGroup>
    <PackageReference Include="Microsoft.EntityFrameworkCore.SqlServer" Version="8.0.0" />
    <PackageReference Include="Microsoft.Azure.Cosmos" Version="3.38.0" />
  </ItemGroup>
</Project>
```

### Configuration Patterns

**appsettings.json:**

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=...;Database=...;"
  },
  "Azure": {
    "CosmosDb": {
      "Endpoint": "",
      "Key": ""
    }
  }
}
```

**Read from environment:**

```csharp
// Program.cs (modern .NET)
var builder = WebApplication.CreateBuilder(args);

// Connection string from environment
var connectionString = Environment.GetEnvironmentVariable("SQL_CONNECTION_STRING")
    ?? builder.Configuration.GetConnectionString("DefaultConnection");

builder.Services.AddDbContext<TodoContext>(options =>
    options.UseSqlServer(connectionString));
```

### Deployment Options

#### App Service Deployment

```bash
azd up
```

**Advantages:**
- Native .NET runtime
- Easy configuration
- Integrated with Visual Studio

#### Static Web Apps + Functions

```bash
azd init --template todo-csharp-sql-swa-func
azd up
```

**Advantages:**
- Serverless functions
- Global CDN
- Cost-effective for variable traffic

### Common Workflows

#### Local Development

```bash
# Restore packages
dotnet restore

# Build solution
dotnet build

# Run API
cd src/api
dotnet run

# Run with hot reload
dotnet watch run
```

#### Entity Framework Migrations

**Create migration:**

```bash
# Install EF Core tools
dotnet tool install --global dotnet-ef

# Create migration
dotnet ef migrations add InitialCreate -p src/api

# Update database
dotnet ef database update -p src/api
```

**Run migrations on Azure:**

```yaml
# azure.yaml - postdeploy hook
services:
  api:
    hooks:
      postdeploy:
        run: dotnet ef database update
        shell: sh
```

#### Environment-Based Configuration

```csharp
// Program.cs
var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseDeveloperExceptionPage();
}
else
{
    app.UseExceptionHandler("/Error");
    app.UseHsts();
}

// Environment-specific appsettings
// appsettings.Development.json
// appsettings.Production.json
```

### Troubleshooting .NET

#### SDK Version Issues

```bash
# Check installed SDKs
dotnet --list-sdks

# Specify SDK version in global.json
{
  "sdk": {
    "version": "8.0.100"
  }
}
```

#### Build Errors

```bash
# Clean solution
dotnet clean

# Restore packages
dotnet restore

# Build with verbose output
dotnet build --verbosity detailed
```

#### Runtime Configuration

```csharp
// Ensure proper port binding for Azure
var port = Environment.GetEnvironmentVariable("PORT") ?? "5000";
builder.WebHost.UseUrls($"http://*:{port}");
```

[↑ Back to Top](#table-of-contents)

---

## Java Guide

### Prerequisites

- **OpenJDK 17 or later** - [Download](https://learn.microsoft.com/java/openjdk/download#openjdk-17)
- **Maven 3.8+** or **Gradle 7.0+**
- **Azure subscription** - [Create free account](https://azure.microsoft.com/free/)

### Installation

#### Windows

```powershell
# Using winget
winget install Microsoft.OpenJDK.17

# Verify
java -version
```

#### macOS

```bash
# Using Homebrew
brew install openjdk@17

# Add to PATH
sudo ln -sfn /opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk \
  /Library/Java/JavaVirtualMachines/openjdk-17.jdk

# Verify
java -version
```

#### Linux

```bash
# Ubuntu/Debian
sudo apt update
sudo apt install openjdk-17-jdk

# Verify
java -version
```

### Build Tool Setup

**Maven:**

```bash
# Install Maven
# macOS
brew install maven

# Linux
sudo apt install maven

# Verify
mvn -version
```

**Gradle:**

```bash
# Install Gradle
# macOS
brew install gradle

# Linux
sdk install gradle 7.6

# Verify
gradle -version
```

### Recommended Templates

**todo-java-mongo** - Spring Boot + MongoDB

```bash
azd init --template todo-java-mongo
azd up
```

**todo-java-mongo-aca** - Spring Boot on Container Apps

```bash
azd init --template todo-java-mongo-aca
azd up
```

### Project Structure

```
todo-java-mongo/
├── azure.yaml
├── infra/
├── src/
│   ├── pom.xml              # Maven configuration
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/
│   │   │   │   └── com/microsoft/todo/
│   │   │   │       ├── TodoApplication.java
│   │   │   │       ├── controller/
│   │   │   │       ├── model/
│   │   │   │       └── repository/
│   │   │   └── resources/
│   │   │       └── application.properties
│   │   └── test/
│   └── mvnw                # Maven wrapper
└── .github/workflows/
```

**pom.xml Configuration:**

```xml
<project>
  <modelVersion>4.0.0</modelVersion>
  <parent>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-parent</artifactId>
    <version>3.2.0</version>
  </parent>

  <groupId>com.microsoft</groupId>
  <artifactId>todo-api</artifactId>
  <version>1.0.0</version>

  <dependencies>
    <dependency>
      <groupId>org.springframework.boot</groupId>
      <artifactId>spring-boot-starter-web</artifactId>
    </dependency>
    <dependency>
      <groupId>org.springframework.boot</groupId>
      <artifactId>spring-boot-starter-data-mongodb</artifactId>
    </dependency>
  </dependencies>
</project>
```

### Spring Boot Patterns

**Main Application:**

```java
@SpringBootApplication
public class TodoApplication {
    public static void main(String[] args) {
        SpringApplication.run(TodoApplication.class, args);
    }
}
```

**Controller:**

```java
@RestController
@RequestMapping("/api/todos")
public class TodoController {

    @Autowired
    private TodoRepository repository;

    @GetMapping
    public List<Todo> getAllTodos() {
        return repository.findAll();
    }

    @PostMapping
    public Todo createTodo(@RequestBody Todo todo) {
        return repository.save(todo);
    }
}
```

### Deployment Options

#### App Service Deployment

```bash
azd up
```

**Advantages:**
- Native Java runtime
- Tomcat included
- Easy configuration

#### Container Apps Deployment

```bash
azd init --template todo-java-mongo-aca
azd up
```

**Advantages:**
- Custom JVM settings
- Better resource control
- Advanced scaling

### Common Workflows

#### Local Development

```bash
# Using Maven
./mvnw spring-boot:run

# Or with installed Maven
mvn spring-boot:run

# Using Gradle
./gradlew bootRun
```

#### Environment Variables in Java

**Access variables:**

```java
// In application
String databaseUrl = System.getenv("DATABASE_URL");

// In Spring Boot
@Value("${database.url}")
private String databaseUrl;
```

**application.properties:**

```properties
# Use environment variables
spring.data.mongodb.uri=${MONGODB_URI}
server.port=${PORT:8080}
```

#### Database Connectivity

**MongoDB Configuration:**

```java
@Configuration
public class MongoConfig {

    @Value("${spring.data.mongodb.uri}")
    private String mongoUri;

    @Bean
    public MongoClient mongoClient() {
        return MongoClients.create(mongoUri);
    }
}
```

### Troubleshooting Java

#### JDK Version Issues

```bash
# Check Java version
java -version

# Check JAVA_HOME
echo $JAVA_HOME

# Set JAVA_HOME (Linux/macOS)
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk
```

#### Build Tool Problems

```bash
# Clean Maven build
./mvnw clean install

# Clear Maven cache
rm -rf ~/.m2/repository

# Gradle clean
./gradlew clean build
```

#### Memory Configuration

**For App Service:**

```bash
# Set Java options
az webapp config appsettings set \
  --name <app-name> --resource-group <rg> \
  --settings JAVA_OPTS="-Xms512m -Xmx1024m"
```

**For Container Apps:**

```dockerfile
# In Dockerfile
ENV JAVA_OPTS="-Xms512m -Xmx1024m"
CMD ["java", "$JAVA_OPTS", "-jar", "app.jar"]
```

[↑ Back to Top](#table-of-contents)

---

## Container-Based Guide

### Prerequisites

- **Docker Desktop** - [Download](https://docs.docker.com/get-docker/)
- **Container registry access** (optional for private registries)
- **Azure subscription** - [Create free account](https://azure.microsoft.com/free/)

### Installation

#### Windows

```powershell
# Using winget
winget install Docker.DockerDesktop

# Start Docker Desktop
# Verify
docker --version
docker-compose --version
```

#### macOS

```bash
# Download Docker Desktop from docker.com
# Or use Homebrew
brew install --cask docker

# Start Docker Desktop
# Verify
docker --version
```

#### Linux

```bash
# Ubuntu/Debian
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Add user to docker group
sudo usermod -aG docker $USER

# Verify
docker --version
```

### Docker Compose Setup

**For local development:**

```yaml
# docker-compose.yml
version: '3.8'

services:
  api:
    build: ./src/api
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=development
      - MONGODB_URI=mongodb://mongo:27017/todos
    depends_on:
      - mongo

  web:
    build: ./src/web
    ports:
      - "8080:80"
    environment:
      - API_URL=http://api:3000

  mongo:
    image: mongo:6
    ports:
      - "27017:27017"
    volumes:
      - mongo-data:/data/db

volumes:
  mongo-data:
```

### When to Use Containers

**Use containers when:**
- Need custom runtime or dependencies
- Building microservices architecture
- Want consistent dev/prod environments
- Require specific OS-level packages
- Running multiple services together
- Need precise version control

**Use native deployment when:**
- Simple single-service app
- No custom dependencies
- Want simplest deployment
- Using standard runtime versions

### Container App Templates

**Container Apps (`-aca` suffix):**
- Serverless container hosting
- Event-driven scaling
- KEDA integration
- Good for microservices

**AKS (`-aks` suffix):**
- Full Kubernetes orchestration
- Advanced networking
- Complex multi-container apps
- Self-managed cluster

**Examples:**

```bash
# Node.js on Container Apps
azd init --template todo-nodejs-mongo-aca

# Python on Container Apps
azd init --template todo-python-mongo-aca

# Java on Container Apps
azd init --template todo-java-mongo-aca

# Node.js on AKS
azd init --template todo-nodejs-mongo-aks
```

### Project Structure

```
todo-app-aca/
├── azure.yaml
├── infra/
├── docker-compose.yml       # Local development
├── src/
│   ├── api/
│   │   ├── Dockerfile
│   │   ├── .dockerignore
│   │   └── src/
│   └── web/
│       ├── Dockerfile
│       └── src/
└── .github/workflows/
```

### Dockerfile Best Practices

#### Multi-Stage Builds

**Node.js Example:**

```dockerfile
# Stage 1: Build
FROM node:18-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .
RUN npm run build

# Stage 2: Production
FROM node:18-alpine
WORKDIR /app
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
EXPOSE 3000
CMD ["node", "dist/index.js"]
```

**Python Example:**

```dockerfile
# Stage 1: Build
FROM python:3.11-slim AS build
WORKDIR /app
COPY requirements.txt .
RUN pip install --user --no-cache-dir -r requirements.txt

# Stage 2: Production
FROM python:3.11-slim
WORKDIR /app
COPY --from=build /root/.local /root/.local
COPY . .
ENV PATH=/root/.local/bin:$PATH
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

#### .dockerignore

```
# .dockerignore
node_modules
.git
.gitignore
.env
*.md
.vscode
.azure
__pycache__
*.pyc
.pytest_cache
dist
build
```

### Deployment Options

#### Azure Container Apps

```bash
azd up
```

**Features:**
- Automatic HTTPS
- Auto-scaling (0 to N)
- Managed identity support
- Integrated with Azure services
- KEDA event-driven scaling

**Scaling Configuration:**

```bicep
// infra/main.bicep
resource containerApp 'Microsoft.App/containerApps@2023-05-01' = {
  properties: {
    template: {
      scale: {
        minReplicas: 0
        maxReplicas: 10
        rules: [
          {
            name: 'http-rule'
            http: {
              metadata: {
                concurrentRequests: '50'
              }
            }
          }
        ]
      }
    }
  }
}
```

#### Azure Kubernetes Service

```bash
azd init --template todo-nodejs-mongo-aks
azd up
```

**Features:**
- Full Kubernetes control
- Custom networking
- Advanced orchestration
- Service mesh integration

**Kubernetes Manifests:**

```yaml
# infra/k8s/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - name: api
        image: ${CONTAINER_REGISTRY}/api:latest
        ports:
        - containerPort: 3000
        env:
        - name: MONGODB_URI
          valueFrom:
            secretKeyRef:
              name: db-secret
              key: connection-string
```

#### Container Instances

- For simple batch jobs
- No orchestration needed
- Pay per second

### Common Workflows

#### Local Container Development

```bash
# Build and run with docker-compose
docker-compose up --build

# Run in detached mode
docker-compose up -d

# View logs
docker-compose logs -f api

# Stop containers
docker-compose down

# Rebuild specific service
docker-compose up --build api
```

#### Building and Pushing Images

```bash
# Build image
docker build -t myapp:latest ./src/api

# Tag for Azure Container Registry
docker tag myapp:latest myregistry.azurecr.io/myapp:latest

# Login to ACR
az acr login --name myregistry

# Push image
docker push myregistry.azurecr.io/myapp:latest
```

#### Scaling Configuration

**Container Apps:**

```bash
# Scale manually
az containerapp update \
  --name myapp \
  --resource-group myrg \
  --min-replicas 2 \
  --max-replicas 10
```

**AKS:**

```bash
# Scale deployment
kubectl scale deployment api --replicas=5

# Horizontal Pod Autoscaler
kubectl autoscale deployment api \
  --min=2 --max=10 \
  --cpu-percent=70
```

### Troubleshooting Containers

#### Build Failures

```bash
# Build with no cache
docker build --no-cache -t myapp .

# Verbose output
docker build --progress=plain -t myapp .

# Check build context size
docker build -t myapp . 2>&1 | grep "Sending build context"
```

#### Registry Authentication

```bash
# Azure Container Registry
az acr login --name myregistry

# Verify credentials
cat ~/.docker/config.json

# Service principal authentication
az acr login --name myregistry \
  --username <sp-id> \
  --password <sp-password>
```

#### Container Startup Issues

```bash
# View container logs
docker logs <container-id>

# Inspect container
docker inspect <container-id>

# Execute shell in running container
docker exec -it <container-id> /bin/sh

# Check container health
docker ps -a
```

**Common issues:**
- Wrong port exposed
- Missing environment variables
- Incorrect entrypoint/command
- Health check failures

[↑ Back to Top](#table-of-contents)

---

# Part 5: Common Workflows

Now that you've done your first deployment, here are the most common day-to-day operations:

## Make Code Changes → Deploy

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

## Update Infrastructure → Provision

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

## Switch Environments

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

## Set Environment Variables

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

See language-specific sections for details:
- [Node.js Environment Variables](#environment-variables-in-nodejs)
- [Python Environment Variables](#environment-variables-in-python)
- [.NET Environment Variables](#configuration-patterns)
- [Java Environment Variables](#environment-variables-in-java)

## Monitor Your Application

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

## Delete Resources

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

[↑ Back to Top](#table-of-contents)

---

# Part 6: Next Steps & Resources

Congratulations! You've successfully:
- ✅ Installed azd
- ✅ Deployed your first application to Azure
- ✅ Understood the project structure
- ✅ Learned language-specific patterns
- ✅ Mastered common workflows

## Continue Learning

**1. Explore More Templates**

Browse the **[Template Repository](template-repository.md)** for detailed information on 30+ templates:
- Node.js, Python (Django/FastAPI/Flask), .NET, Java
- Template selection guide by language, database, hosting
- Quick start commands and customization tips

Or browse the online [template gallery](https://azure.github.io/awesome-azd/).

**2. Troubleshooting Help**

If you encounter issues, see the **[Troubleshooting Guide](troubleshooting.md)**:
- Installation, authentication, and deployment errors
- Debug mode and diagnostic commands
- Links to GitHub Discussions and official support

**3. Read the Comprehensive Guide**

For deeper understanding, see **[Comprehensive Guide](comprehensive-guide.md)**:
- Complete azure.yaml schema reference
- All azd commands explained
- Advanced topics (CI/CD, custom templates)
- Infrastructure as Code deep-dive

**4. Create Your Own Template**

Start with a starter template:
```bash
azd init --template azd-starter-bicep  # Bicep template
azd init --template azd-starter-terraform  # Terraform template
```

Or convert your existing application:
- Follow the [Make Your Project azd-Compatible](https://learn.microsoft.com/azure/developer/azure-developer-cli/make-azd-compatible) guide

**5. Join the Community**

- [GitHub Discussions](https://github.com/Azure/azure-dev/discussions) - Ask questions, share projects
- [Awesome azd](https://azure.github.io/awesome-azd/) - Community templates
- [Microsoft Learn](https://learn.microsoft.com/training/paths/azure-developer-cli) - Official training path

## Common Next Questions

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
- Choose and use language-specific tools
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

## Resources

### Official Documentation

- **[Azure Developer CLI Overview](https://learn.microsoft.com/azure/developer/azure-developer-cli/)** - Main documentation
- **[Supported Languages & Environments](https://learn.microsoft.com/azure/developer/azure-developer-cli/supported-languages-environments)** - Language support matrix

### Language-Specific

- **Node.js:**
  - [Node.js Download](https://nodejs.org/)
  - [npm Documentation](https://docs.npmjs.com/)
  - [Express.js](https://expressjs.com/)

- **Python:**
  - [Python Download](https://www.python.org/downloads/)
  - [uv Documentation](https://docs.astral.sh/uv/)
  - [FastAPI](https://fastapi.tiangolo.com/)
  - [Django](https://www.djangoproject.com/)
  - [Flask](https://flask.palletsprojects.com/)
  - [Python azd Templates Overview](https://learn.microsoft.com/azure/developer/python/overview-azd-templates)

- **.NET:**
  - [.NET Download](https://dotnet.microsoft.com/download)
  - [ASP.NET Core Documentation](https://docs.microsoft.com/aspnet/core)
  - [Entity Framework Core](https://docs.microsoft.com/ef/core/)

- **Java:**
  - [OpenJDK 17](https://learn.microsoft.com/java/openjdk/download#openjdk-17)
  - [Spring Boot](https://spring.io/projects/spring-boot)
  - [Maven](https://maven.apache.org/)

- **Containers:**
  - [Docker Documentation](https://docs.docker.com/)
  - [Azure Container Apps](https://learn.microsoft.com/azure/container-apps/)
  - [Azure Kubernetes Service](https://learn.microsoft.com/azure/aks/)

### Related Documentation

- [Template Repository](template-repository.md) - All azd templates
- [Troubleshooting Guide](troubleshooting.md) - Common issues
- [Comprehensive Guide](comprehensive-guide.md) - Complete reference

---

*This guide is part of the azd-maxxing Claude Code plugin. For more azd resources, see [azd-links.md](../azd-links.md).*
