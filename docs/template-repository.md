# Azure Developer CLI Template Repository

A comprehensive catalog of all official Azure Developer CLI (azd) templates, organized by language and platform.

## Table of Contents

- [Overview](#overview)
- [Template Categories](#template-categories)
- [Node.js Templates](#nodejs-templates)
- [Python Templates](#python-templates)
- [.NET/C# Templates](#netc-templates)
- [Java Templates](#java-templates)
- [Starter Templates](#starter-templates)
- [Template Selection Guide](#template-selection-guide)
- [Resources](#resources)

---

## Overview

Azure Developer CLI templates are production-ready starter projects that include:
- **Application code** - Working reference implementation
- **Infrastructure as Code** - Bicep or Terraform files
- **azure.yaml configuration** - Project structure definition
- **CI/CD pipelines** - GitHub Actions or Azure DevOps
- **Dev container** - VS Code development environment

### Using Templates

Initialize a new project from a template:

```bash
# List available templates
azd template list

# Initialize from a specific template
azd init --template <template-name>

# Example: Initialize Node.js + MongoDB template
azd init --template todo-nodejs-mongo
```

### Template Structure

Every azd template includes:

```
template-name/
├── azure.yaml              # Project configuration
├── infra/                  # Infrastructure as Code
│   ├── main.bicep         # Main infrastructure file
│   └── modules/           # Reusable modules
├── src/                    # Application source code
├── .github/workflows/     # CI/CD pipelines
└── .devcontainer/         # Dev container configuration
```

---

## Template Categories

### By Hosting Platform

| Platform | Description | Template Suffix |
|----------|-------------|-----------------|
| **Azure App Service** | Fully managed PaaS for web apps | (no suffix) |
| **Azure Container Apps** | Serverless container hosting | `-aca` |
| **Azure Kubernetes Service** | Orchestrated containers | `-aks` |
| **Azure Static Web Apps + Functions** | Frontend + serverless API | `-swa-func` |

### By Database

| Database | Description | Azure Service |
|----------|-------------|---------------|
| **MongoDB** | Document database | Azure Cosmos DB API for MongoDB |
| **PostgreSQL** | Relational database | Azure Database for PostgreSQL |
| **SQL Database** | Microsoft SQL | Azure SQL Database |
| **Cosmos DB (NoSQL)** | Multi-model database | Azure Cosmos DB Core API |

### By Infrastructure Provider

| Provider | Description | File Format |
|----------|-------------|-------------|
| **Bicep** | Azure-native IaC | `.bicep` files |
| **Terraform** | Multi-cloud IaC | `.tf` files |

---

## Node.js Templates

### 1. React Web App with Node.js API and MongoDB

**Template Name:** `todo-nodejs-mongo`

**Repository:** https://github.com/azure-samples/todo-nodejs-mongo

**Description:** Full-stack React + Express.js application with MongoDB backend, deployed to Azure App Service.

**Architecture:**
- **Frontend:** React.js (App Service)
- **Backend:** Express.js API (App Service)
- **Database:** Azure Cosmos DB API for MongoDB
- **Infrastructure:** Bicep

**Azure Services:**
- 2× Azure App Service (web + API)
- Azure Cosmos DB
- Application Insights

**Prerequisites:**
- Node.js 18 LTS or later
- Azure subscription

**Quick Start:**
```bash
azd init --template todo-nodejs-mongo
azd up
```

**Customization Tips:**
- Modify `src/web` for frontend changes
- Update `src/api` for backend logic
- Edit `infra/main.bicep` for infrastructure changes
- Configure environment variables with `azd env set KEY value`

---

### 2. React Web App with Node.js API and MongoDB (Terraform)

**Template Name:** `todo-nodejs-mongo-terraform`

**Repository:** https://github.com/azure-samples/todo-nodejs-mongo-terraform

**Description:** Same architecture as `todo-nodejs-mongo` but uses Terraform instead of Bicep.

**Architecture:**
- **Frontend:** React.js (App Service)
- **Backend:** Express.js API (App Service)
- **Database:** Azure Cosmos DB API for MongoDB
- **Infrastructure:** Terraform

**Azure Services:**
- 2× Azure App Service (web + API)
- Azure Cosmos DB
- Application Insights

**Prerequisites:**
- Node.js 18 LTS or later
- Terraform installed
- Azure subscription

**Quick Start:**
```bash
azd init --template todo-nodejs-mongo-terraform
azd up
```

**Customization Tips:**
- Edit `.tf` files in `infra/` for infrastructure
- Terraform state stored in Azure Storage
- Configure remote backend in `infra/providers.tf`

---

### 3. Containerized React Web App with Node.js API and MongoDB

**Template Name:** `todo-nodejs-mongo-aca`

**Repository:** https://github.com/azure-samples/todo-nodejs-mongo-aca

**Description:** Containerized full-stack application deployed to Azure Container Apps.

**Architecture:**
- **Frontend:** React.js container (Container Apps)
- **Backend:** Express.js API container (Container Apps)
- **Database:** Azure Cosmos DB API for MongoDB
- **Infrastructure:** Bicep

**Azure Services:**
- Azure Container Apps Environment
- 2× Container Apps (web + API)
- Azure Cosmos DB
- Azure Container Registry
- Application Insights

**Prerequisites:**
- Node.js 18 LTS or later
- Docker Desktop
- Azure subscription

**Quick Start:**
```bash
azd init --template todo-nodejs-mongo-aca
azd up
```

**Customization Tips:**
- Edit `Dockerfile` in `src/web` and `src/api`
- Scale configuration in `infra/main.bicep`
- Add additional containers as needed
- Configure scaling rules with `minReplicas` and `maxReplicas`

---

### 4. Static React Web App + Functions with Node.js API and MongoDB

**Template Name:** `todo-nodejs-mongo-swa-func`

**Repository:** https://github.com/azure-samples/todo-nodejs-mongo-swa-func

**Description:** Serverless architecture with Static Web Apps for frontend and Functions for backend.

**Architecture:**
- **Frontend:** React.js (Static Web Apps)
- **Backend:** Azure Functions (Node.js)
- **Database:** Azure Cosmos DB API for MongoDB
- **Infrastructure:** Bicep

**Azure Services:**
- Azure Static Web Apps
- Azure Functions
- Azure Cosmos DB
- Application Insights

**Prerequisites:**
- Node.js 18 LTS or later
- Azure Static Web Apps CLI (optional for local dev)
- Azure subscription

**Quick Start:**
```bash
azd init --template todo-nodejs-mongo-swa-func
azd up
```

**Customization Tips:**
- Frontend builds automatically with SWA
- Add functions in `src/api` directory
- Configure routing in `staticwebapp.config.json`
- Free tier available for Static Web Apps

---

### 5. Kubernetes React Web App with Node.js API and MongoDB

**Template Name:** `todo-nodejs-mongo-aks`

**Repository:** https://github.com/Azure-Samples/todo-nodejs-mongo-aks

**Description:** Full-stack application deployed to Azure Kubernetes Service.

**Architecture:**
- **Frontend:** React.js container (AKS)
- **Backend:** Express.js API container (AKS)
- **Database:** Azure Cosmos DB API for MongoDB
- **Infrastructure:** Bicep + Kubernetes manifests

**Azure Services:**
- Azure Kubernetes Service (AKS)
- Azure Cosmos DB
- Azure Container Registry
- Application Insights

**Prerequisites:**
- Node.js 18 LTS or later
- Docker Desktop
- kubectl CLI
- Azure subscription

**Quick Start:**
```bash
azd init --template todo-nodejs-mongo-aks
azd up
```

**Customization Tips:**
- Edit Kubernetes manifests in `infra/k8s/`
- Scale deployments with `kubectl scale`
- Configure ingress for external access
- Use Helm charts for complex deployments

---

## Python Templates

### ToDo Application Templates

#### 6. React Web App with Python API and MongoDB

**Template Name:** `todo-python-mongo`

**Repository:** https://github.com/azure-samples/todo-python-mongo

**Description:** Full-stack React + FastAPI application with MongoDB backend.

**Architecture:**
- **Frontend:** React.js (App Service)
- **Backend:** FastAPI (App Service)
- **Database:** Azure Cosmos DB API for MongoDB
- **Infrastructure:** Bicep

**Azure Services:**
- 2× Azure App Service (web + API)
- Azure Cosmos DB
- Application Insights

**Prerequisites:**
- Python 3.8 or later
- uv (recommended) or pip
- Azure subscription

**Quick Start:**
```bash
azd init --template todo-python-mongo
azd up
```

**Customization Tips:**
- Use `uv` for faster dependency management
- Modify `requirements.txt` or `pyproject.toml`
- Configure CORS in FastAPI settings
- Add database migrations as needed

---

#### 7. React Web App with Python API and MongoDB (Terraform)

**Template Name:** `todo-python-mongo-terraform`

**Repository:** https://github.com/azure-samples/todo-python-mongo-terraform

**Description:** Same as `todo-python-mongo` but with Terraform infrastructure.

**Architecture:**
- **Frontend:** React.js (App Service)
- **Backend:** FastAPI (App Service)
- **Database:** Azure Cosmos DB API for MongoDB
- **Infrastructure:** Terraform

**Azure Services:**
- 2× Azure App Service (web + API)
- Azure Cosmos DB
- Application Insights

---

#### 8. Containerized React Web App with Python API and MongoDB

**Template Name:** `todo-python-mongo-aca`

**Repository:** https://github.com/azure-samples/todo-python-mongo-aca

**Description:** Containerized Python application on Container Apps.

**Architecture:**
- **Frontend:** React.js container (Container Apps)
- **Backend:** FastAPI container (Container Apps)
- **Database:** Azure Cosmos DB API for MongoDB
- **Infrastructure:** Bicep

**Azure Services:**
- Azure Container Apps Environment
- 2× Container Apps (web + API)
- Azure Cosmos DB
- Azure Container Registry

---

#### 9. Static React Web App + Functions with Python API and MongoDB

**Template Name:** `todo-python-mongo-swa-func`

**Repository:** https://github.com/Azure-Samples/todo-python-mongo-swa-func

**Description:** Serverless Python Functions with Static Web Apps frontend.

**Architecture:**
- **Frontend:** React.js (Static Web Apps)
- **Backend:** Azure Functions (Python)
- **Database:** Azure Cosmos DB API for MongoDB
- **Infrastructure:** Bicep

**Azure Services:**
- Azure Static Web Apps
- Azure Functions
- Azure Cosmos DB

---

### Django Framework Templates

#### 10. Django with PostgreSQL Flexible Server (Container Apps)

**Template Name:** `azure-django-postgres-flexible-aca`

**Repository:** https://github.com/Azure-Samples/azure-django-postgres-flexible-aca

**Description:** Production-ready Django application with PostgreSQL on Container Apps.

**Architecture:**
- **Framework:** Django 4.x
- **Database:** Azure Database for PostgreSQL Flexible Server
- **Hosting:** Azure Container Apps
- **Infrastructure:** Bicep

**Azure Services:**
- Azure Container Apps
- Azure Database for PostgreSQL Flexible Server
- Azure Container Registry
- Application Insights

**Prerequisites:**
- Python 3.8 or later
- uv (recommended) or pip
- Docker Desktop
- Azure subscription

**Quick Start:**
```bash
azd init --template azure-django-postgres-flexible-aca
azd up
```

**Customization Tips:**
- Configure Django settings in `src/settings/`
- Run migrations: `python manage.py migrate`
- Use Django admin at `/admin`
- Static files served via Azure Storage (optional)

---

#### 11. Django with PostgreSQL Flexible Server (App Service)

**Template Name:** `azure-django-postgres-flexible-appservice`

**Repository:** https://github.com/Azure-Samples/azure-django-postgres-flexible-appservice

**Description:** Django on App Service with PostgreSQL Flexible Server.

**Architecture:**
- **Framework:** Django 4.x
- **Database:** Azure Database for PostgreSQL Flexible Server
- **Hosting:** Azure App Service (Linux)
- **Infrastructure:** Bicep

**Azure Services:**
- Azure App Service (Linux)
- Azure Database for PostgreSQL Flexible Server
- Application Insights

**Customization Tips:**
- App Service native deployment (no containers)
- Configure startup command in `infra/main.bicep`
- Use App Service SSH for debugging
- Enable continuous deployment with GitHub Actions

---

#### 12. Django with Cosmos DB for PostgreSQL (Container Apps)

**Template Name:** `azure-django-cosmos-postgres-aca`

**Repository:** https://github.com/Azure-Samples/azure-django-cosmos-postgres-aca

**Description:** Django with globally distributed Cosmos DB for PostgreSQL.

**Architecture:**
- **Framework:** Django 4.x
- **Database:** Azure Cosmos DB for PostgreSQL
- **Hosting:** Azure Container Apps
- **Infrastructure:** Bicep

**Azure Services:**
- Azure Container Apps
- Azure Cosmos DB for PostgreSQL
- Azure Container Registry

**Customization Tips:**
- Multi-region replication available
- Higher performance than Flexible Server
- Configure connection pooling for efficiency

---

#### 13. Django with Cosmos DB for PostgreSQL (App Service)

**Template Name:** `azure-django-cosmos-postgres-appservice`

**Repository:** https://github.com/Azure-Samples/azure-django-cosmos-postgres-appservice

**Description:** Django on App Service with Cosmos DB for PostgreSQL.

**Architecture:**
- **Framework:** Django 4.x
- **Database:** Azure Cosmos DB for PostgreSQL
- **Hosting:** Azure App Service (Linux)
- **Infrastructure:** Bicep

---

#### 14. Django with PostgreSQL Addon (Container Apps)

**Template Name:** `azure-django-postgres-addon-aca`

**Repository:** https://github.com/Azure-Samples/azure-django-postgres-addon-aca

**Description:** Django using Container Apps PostgreSQL addon for simplified setup.

**Architecture:**
- **Framework:** Django 4.x
- **Database:** PostgreSQL (Container Apps Addon)
- **Hosting:** Azure Container Apps
- **Infrastructure:** Bicep

**Customization Tips:**
- Addon automatically provisions PostgreSQL
- Simplified connection configuration
- Good for development and testing

---

### FastAPI Framework Templates

#### 15. FastAPI with PostgreSQL Flexible Server (Container Apps)

**Template Name:** `azure-fastapi-postgres-flexible-aca`

**Repository:** https://github.com/Azure-Samples/azure-fastapi-postgres-flexible-aca

**Description:** Modern async FastAPI with PostgreSQL on Container Apps.

**Architecture:**
- **Framework:** FastAPI 0.100+
- **Database:** Azure Database for PostgreSQL Flexible Server
- **Hosting:** Azure Container Apps
- **Infrastructure:** Bicep

**Azure Services:**
- Azure Container Apps
- Azure Database for PostgreSQL Flexible Server
- Azure Container Registry

**Prerequisites:**
- Python 3.8 or later
- uv (recommended) or pip
- Docker Desktop

**Quick Start:**
```bash
azd init --template azure-fastapi-postgres-flexible-aca
azd up
```

**Customization Tips:**
- FastAPI auto-generates OpenAPI docs at `/docs`
- Async database operations with SQLAlchemy
- Use Pydantic for request/response validation
- Add authentication with OAuth2

---

#### 16. FastAPI with PostgreSQL Flexible Server (App Service)

**Template Name:** `azure-fastapi-postgres-flexible-appservice`

**Repository:** https://github.com/Azure-Samples/azure-fastapi-postgres-flexible-appservice

**Description:** FastAPI on App Service with PostgreSQL.

---

#### 17. FastAPI with Cosmos DB for PostgreSQL (Container Apps)

**Template Name:** `azure-fastapi-cosmos-postgres-aca`

**Repository:** https://github.com/Azure-Samples/azure-fastapi-cosmos-postgres-aca

**Description:** FastAPI with globally distributed Cosmos DB for PostgreSQL.

---

#### 18. FastAPI with Cosmos DB for PostgreSQL (App Service)

**Template Name:** `azure-fastapi-cosmos-postgres-appservice`

**Repository:** https://github.com/Azure-Samples/azure-fastapi-cosmos-postgres-appservice

**Description:** FastAPI on App Service with Cosmos DB for PostgreSQL.

---

#### 19. FastAPI with PostgreSQL Addon (Container Apps)

**Template Name:** `azure-fastapi-postgres-addon-aca`

**Repository:** https://github.com/Azure-Samples/azure-fastapi-postgres-addon-aca

**Description:** FastAPI using Container Apps PostgreSQL addon.

---

### Flask Framework Templates

#### 20. Flask with PostgreSQL Flexible Server (Container Apps)

**Template Name:** `azure-flask-postgres-flexible-aca`

**Repository:** https://github.com/Azure-Samples/azure-flask-postgres-flexible-aca

**Description:** Lightweight Flask application with PostgreSQL on Container Apps.

**Architecture:**
- **Framework:** Flask 2.x
- **Database:** Azure Database for PostgreSQL Flexible Server
- **Hosting:** Azure Container Apps
- **Infrastructure:** Bicep

**Azure Services:**
- Azure Container Apps
- Azure Database for PostgreSQL Flexible Server
- Azure Container Registry

**Quick Start:**
```bash
azd init --template azure-flask-postgres-flexible-aca
azd up
```

**Customization Tips:**
- Flask is microframework - add extensions as needed
- Use Flask-SQLAlchemy for ORM
- Configure blueprints for modular code
- Add Flask-Login for authentication

---

#### 21. Flask with PostgreSQL Flexible Server (App Service)

**Template Name:** `azure-flask-postgres-flexible-appservice`

**Repository:** https://github.com/Azure-Samples/azure-flask-postgres-flexible-appservice

**Description:** Flask on App Service with PostgreSQL.

---

#### 22. Flask with Cosmos DB for PostgreSQL (Container Apps)

**Template Name:** `azure-flask-cosmos-postgres-aca`

**Repository:** https://github.com/Azure-Samples/azure-flask-cosmos-postgres-aca

**Description:** Flask with Cosmos DB for PostgreSQL on Container Apps.

---

#### 23. Flask with Cosmos DB for PostgreSQL (App Service)

**Template Name:** `azure-flask-cosmos-postgres-appservice`

**Repository:** https://github.com/Azure-Samples/azure-flask-cosmos-postgres-appservice

**Description:** Flask on App Service with Cosmos DB for PostgreSQL.

---

#### 24. Flask with PostgreSQL Addon (Container Apps)

**Template Name:** `azure-flask-postgres-addon-aca`

**Repository:** https://github.com/Azure-Samples/azure-flask-postgres-addon-aca

**Description:** Flask using Container Apps PostgreSQL addon.

---

#### 25. Flask with Cosmos DB for MongoDB (Container Apps)

**Template Name:** `azure-flask-cosmos-mongodb-aca`

**Repository:** https://github.com/Azure-Samples/azure-flask-cosmos-mongodb-aca

**Description:** Flask with MongoDB on Container Apps.

**Architecture:**
- **Framework:** Flask 2.x
- **Database:** Azure Cosmos DB for MongoDB
- **Hosting:** Azure Container Apps
- **Infrastructure:** Bicep

**Customization Tips:**
- Use PyMongo for database operations
- Configure MongoDB connection string
- Add Flask-PyMongo for easier integration

---

#### 26. Flask with Cosmos DB for MongoDB (App Service)

**Template Name:** `azure-flask-cosmos-mongodb-appservice`

**Repository:** https://github.com/Azure-Samples/azure-flask-cosmos-mongodb-appservice

**Description:** Flask on App Service with MongoDB.

---

## .NET/C# Templates

### 27. React Web App with C# API and Cosmos DB SQL API

**Template Name:** `todo-csharp-cosmos-sql`

**Repository:** https://github.com/Azure-Samples/todo-csharp-cosmos-sql

**Description:** Full-stack ASP.NET Core application with Cosmos DB NoSQL.

**Architecture:**
- **Frontend:** React.js (App Service)
- **Backend:** ASP.NET Core Web API (App Service)
- **Database:** Azure Cosmos DB for NoSQL
- **Infrastructure:** Bicep

**Azure Services:**
- 2× Azure App Service (web + API)
- Azure Cosmos DB
- Application Insights

**Prerequisites:**
- .NET 6.0 SDK or later
- Azure subscription

**Quick Start:**
```bash
azd init --template todo-csharp-cosmos-sql
azd up
```

**Customization Tips:**
- Edit controllers in `src/api/Controllers/`
- Configure Cosmos DB in `Program.cs`
- Use Entity Framework Core if preferred
- Add authentication with ASP.NET Core Identity

---

### 28. React Web App with C# API and SQL Database

**Template Name:** `todo-csharp-sql`

**Repository:** https://github.com/azure-samples/todo-csharp-sql

**Description:** ASP.NET Core with Azure SQL Database.

**Architecture:**
- **Frontend:** React.js (App Service)
- **Backend:** ASP.NET Core Web API (App Service)
- **Database:** Azure SQL Database
- **Infrastructure:** Bicep

**Azure Services:**
- 2× Azure App Service (web + API)
- Azure SQL Database
- Application Insights

**Customization Tips:**
- Use Entity Framework Core migrations
- Configure connection string securely
- Add SQL authentication or managed identity
- Configure database firewall rules

---

### 29. Static React Web App + Functions with C# API and SQL Database

**Template Name:** `todo-csharp-sql-swa-func`

**Repository:** https://github.com/Azure-Samples/todo-csharp-sql-swa-func

**Description:** Serverless C# Functions with Static Web Apps.

**Architecture:**
- **Frontend:** React.js (Static Web Apps)
- **Backend:** Azure Functions (C#)
- **Database:** Azure SQL Database
- **Infrastructure:** Bicep

**Azure Services:**
- Azure Static Web Apps
- Azure Functions
- Azure SQL Database

**Customization Tips:**
- Functions use isolated worker process
- Configure Durable Functions for workflows
- Add HTTP triggers in `src/api/`

---

## Java Templates

### 30. React Web App with Java API and MongoDB

**Template Name:** `todo-java-mongo`

**Repository:** https://github.com/Azure-Samples/todo-java-mongo

**Description:** Spring Boot application with MongoDB on App Service.

**Architecture:**
- **Frontend:** React.js (App Service)
- **Backend:** Spring Boot (App Service)
- **Database:** Azure Cosmos DB API for MongoDB
- **Infrastructure:** Bicep

**Azure Services:**
- 2× Azure App Service (web + API)
- Azure Cosmos DB
- Application Insights

**Prerequisites:**
- OpenJDK 17 or later
- Maven or Gradle
- Azure subscription

**Quick Start:**
```bash
azd init --template todo-java-mongo
azd up
```

**Customization Tips:**
- Edit Spring Boot controllers in `src/main/java/`
- Configure MongoDB with Spring Data
- Use Maven wrapper (`mvnw`) for builds
- Add Spring Security for authentication

---

### 31. Containerized React Web App with Java API and MongoDB

**Template Name:** `todo-java-mongo-aca`

**Repository:** https://github.com/Azure-Samples/todo-java-mongo-aca

**Description:** Spring Boot on Container Apps.

**Architecture:**
- **Frontend:** React.js container (Container Apps)
- **Backend:** Spring Boot container (Container Apps)
- **Database:** Azure Cosmos DB API for MongoDB
- **Infrastructure:** Bicep

**Azure Services:**
- Azure Container Apps Environment
- 2× Container Apps (web + API)
- Azure Cosmos DB
- Azure Container Registry

**Customization Tips:**
- Optimize Dockerfile with multi-stage builds
- Configure JVM memory for containers
- Use GraalVM for native images (optional)

---

## Starter Templates

### 32. Hello azd

**Template Name:** `hello-azd`

**Repository:** https://github.com/Azure-Samples/hello-azd

**Description:** Minimal "Hello World" template for learning azd basics.

**Architecture:**
- Simple web application
- Minimal Azure resources
- Basic infrastructure

**Purpose:** Educational template for understanding azd structure.

**Quick Start:**
```bash
azd init --template hello-azd
azd up
```

---

### 33. Bicep Starter Template

**Template Name:** `azd-starter-bicep`

**Repository:** https://github.com/Azure-Samples/azd-starter-bicep

**Description:** Infrastructure-only starter template with Bicep.

**Includes:**
- Basic Bicep infrastructure
- Dev container configuration
- CI/CD pipeline definitions
- No application code

**Purpose:** Starting point for custom Bicep-based templates.

**Quick Start:**
```bash
azd init --template azd-starter-bicep
# Add your application code
azd up
```

**Customization Tips:**
- Add application code in `src/`
- Update `azure.yaml` with services
- Modify `infra/main.bicep` for resources

---

### 34. Terraform Starter Template

**Template Name:** `azd-starter-terraform`

**Repository:** https://github.com/Azure-Samples/azd-starter-terraform

**Description:** Infrastructure-only starter template with Terraform.

**Includes:**
- Basic Terraform configuration
- Dev container configuration
- CI/CD pipeline definitions
- No application code

**Purpose:** Starting point for custom Terraform-based templates.

**Quick Start:**
```bash
azd init --template azd-starter-terraform
# Add your application code
azd up
```

**Customization Tips:**
- Configure remote backend in `infra/providers.tf`
- Add resources in `infra/main.tf`
- Use Terraform modules for reusability

---

## Template Selection Guide

### By Language

| Language | Basic Template | Container | Serverless | Kubernetes |
|----------|---------------|-----------|------------|------------|
| **Node.js** | todo-nodejs-mongo | todo-nodejs-mongo-aca | todo-nodejs-mongo-swa-func | todo-nodejs-mongo-aks |
| **Python** | todo-python-mongo | todo-python-mongo-aca | todo-python-mongo-swa-func | - |
| **Python (Django)** | azure-django-postgres-flexible-appservice | azure-django-postgres-flexible-aca | - | - |
| **Python (FastAPI)** | azure-fastapi-postgres-flexible-appservice | azure-fastapi-postgres-flexible-aca | - | - |
| **Python (Flask)** | azure-flask-postgres-flexible-appservice | azure-flask-postgres-flexible-aca | - | - |
| **.NET** | todo-csharp-sql | - | todo-csharp-sql-swa-func | - |
| **Java** | todo-java-mongo | todo-java-mongo-aca | - | - |

### By Database Type

| Database | Node.js | Python | .NET | Java |
|----------|---------|--------|------|------|
| **MongoDB** | ✓ | ✓ | - | ✓ |
| **PostgreSQL** | - | Django/FastAPI/Flask | - | - |
| **SQL Database** | - | - | ✓ | - |
| **Cosmos DB (NoSQL)** | - | - | ✓ | - |

### By Hosting Platform

| Platform | Best For | Templates |
|----------|----------|-----------|
| **App Service** | Traditional web apps, steady traffic | All base templates (no suffix) |
| **Container Apps** | Microservices, event-driven, variable traffic | `-aca` suffix templates |
| **Static Web Apps + Functions** | JAMstack, global CDN, serverless API | `-swa-func` suffix templates |
| **Kubernetes (AKS)** | Complex orchestration, advanced networking | `-aks` suffix templates |

### Decision Tree

```
Start
  ├─ Need custom runtime or multi-service?
  │   ├─ Yes → Use Container Apps (-aca) or AKS (-aks)
  │   └─ No → Continue
  │
  ├─ Static frontend only?
  │   ├─ Yes → Use Static Web Apps + Functions (-swa-func)
  │   └─ No → Continue
  │
  ├─ Traditional web application?
  │   └─ Yes → Use App Service (base templates)
  │
  └─ Choose language:
      ├─ Node.js → todo-nodejs-mongo
      ├─ Python →
      │   ├─ Full framework → Django
      │   ├─ Modern API → FastAPI
      │   └─ Lightweight → Flask
      ├─ .NET → todo-csharp-sql
      └─ Java → todo-java-mongo
```

### Recommendations

**For Beginners:**
- Start with App Service templates (no suffix)
- Use Bicep for infrastructure
- Choose: `todo-nodejs-mongo`, `todo-python-mongo`, or `todo-csharp-sql`

**For Microservices:**
- Use Container Apps (`-aca` suffix)
- Choose language-specific container template
- Consider AKS for complex orchestration

**For Serverless:**
- Use Static Web Apps + Functions (`-swa-func` suffix)
- Best for event-driven architectures
- Cost-effective for variable traffic

**For Production:**
- Consider managed identity for security
- Use Cosmos DB for global distribution
- Enable Application Insights for monitoring
- Configure CI/CD pipelines

---

## Resources

### Official Galleries

- **[Awesome azd Gallery](https://azure.github.io/awesome-azd/)** - Searchable template gallery with filters
- **[GitHub Topics: azd-templates](https://github.com/topics/azd-templates)** - Browse all azd templates on GitHub
- **[Azure-Samples Organization](https://github.com/Azure-Samples)** - Official Microsoft sample templates

### Documentation

- **[Azure Developer CLI Templates](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/azd-templates)** - Official template documentation
- **[Python azd Templates Overview](https://learn.microsoft.com/en-us/azure/developer/python/overview-azd-templates)** - Python-specific guidance
- **[Make Your Project azd-Compatible](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/make-azd-compatible)** - Create custom templates

### Community

- **[Contribute to Awesome azd](https://azure.github.io/awesome-azd/docs/contribute)** - Submit your own templates
- **[GitHub Discussions](https://github.com/Azure/azure-dev/discussions)** - Ask questions and share ideas
- **[Build Your First azd Template](https://learn.microsoft.com/en-us/training/modules/build-first-azd-template/)** - Microsoft Learn training module

### Related Documentation

- [Getting Started Guide](getting-started.md) - Deploy your first template
- [Language-Specific Guides](language-guides.md) - Detailed language guidance
- [Comprehensive Guide](comprehensive-guide.md) - Complete azd reference
- [Troubleshooting Guide](troubleshooting.md) - Common issues and solutions

---

*This template repository is part of the azd-maxxing Claude Code plugin. For additional resources, see [azd-links.md](../azd-links.md).*
