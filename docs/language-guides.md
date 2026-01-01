# Azure Developer CLI Language Guides

Comprehensive language-specific guides for using Azure Developer CLI with Node.js, Python, .NET, Java, and container-based deployments.

## Table of Contents

- [Overview](#overview)
- [Node.js Guide](#nodejs-guide)
- [Python Guide](#python-guide)
- [.NET Guide](#net-guide)
- [Java Guide](#java-guide)
- [Container-Based Guide](#container-based-guide)
- [Resources](#resources)

---

## Overview

Azure Developer CLI (azd) supports multiple programming languages and deployment patterns. This guide provides language-specific guidance for:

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
- [Getting Started Guide](getting-started.md) - First deployment
- [Troubleshooting Guide](troubleshooting.md) - Common issues
- [Comprehensive Guide](comprehensive-guide.md) - Complete reference

---

*This language guide is part of the azd-maxxing Claude Code plugin. For additional resources, see [azd-links.md](../azd-links.md).*
