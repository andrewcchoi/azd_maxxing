# azure.yaml Schema Reference

Complete reference for azure.yaml configuration file fields and options.

## Top-Level Fields

### name (required)
**Type:** `string`
**Description:** Project identifier used in resource naming
**Example:**
```yaml
name: my-awesome-app
```

### metadata (optional)
**Type:** `object`
**Description:** Additional template metadata
**Fields:**
- `template`: Template identifier with version (e.g., `author/template@1.0.0`)

**Example:**
```yaml
metadata:
  template: azure-samples/todo-python-mongo@1.0.0
```

### services (required)
**Type:** `object`
**Description:** Dictionary of service definitions
**Example:**
```yaml
services:
  api:
    # service configuration
  web:
    # service configuration
```

### hooks (optional)
**Type:** `object`
**Description:** Lifecycle hooks for custom scripts
**Example:**
```yaml
hooks:
  preProvision:
    run: ./scripts/pre-provision.sh
  postDeploy:
    run: npm run migrate
```

---

## Service Configuration

Each service under `services` can have these fields:

### language (required)
**Type:** `string`
**Description:** Application programming language
**Valid Values:**
- `js` / `javascript` - JavaScript/Node.js
- `ts` / `typescript` - TypeScript
- `py` / `python` - Python
- `csharp` / `cs` - C#/.NET
- `java` - Java
- `go` - Go
- `rust` - Rust
- `php` - PHP
- `ruby` - Ruby

**Example:**
```yaml
services:
  api:
    language: python
```

### host (required)
**Type:** `string`
**Description:** Azure hosting service type
**Valid Values:**
- `appservice` - Azure App Service (Web Apps)
- `containerapp` - Azure Container Apps
- `function` - Azure Functions
- `aks` - Azure Kubernetes Service
- `staticwebapp` - Azure Static Web Apps
- `springapp` - Azure Spring Apps

**Example:**
```yaml
services:
  web:
    host: appservice
```

### project (required)
**Type:** `string`
**Description:** Path to service code relative to azure.yaml
**Example:**
```yaml
services:
  api:
    project: ./src/api
```

### dist (optional)
**Type:** `string`
**Description:** Build output directory for deployment
**Example:**
```yaml
services:
  web:
    project: ./src/web
    dist: ./build
```

### docker (optional)
**Type:** `object`
**Description:** Docker configuration for container-based deployments
**Required for:** Container Apps, AKS
**Fields:**
- `path` (required): Path to Dockerfile
- `context` (optional): Build context directory (default: project directory)
- `target` (optional): Build target for multi-stage Dockerfiles
- `platform` (optional): Target platform (e.g., `linux/amd64`)

**Example:**
```yaml
services:
  api:
    docker:
      path: ./Dockerfile
      context: ./src/api
      target: production
      platform: linux/amd64
```

### module (optional)
**Type:** `string`
**Description:** Path to infrastructure module for this service
**Example:**
```yaml
services:
  api:
    module: ./infra/modules/api.bicep
```

### resourceName (optional)
**Type:** `string`
**Description:** Override the Azure resource name
**Example:**
```yaml
services:
  api:
    resourceName: my-custom-api-name
```

### config (optional)
**Type:** `object`
**Description:** Service-specific configuration
**Example:**
```yaml
services:
  api:
    config:
      exposedPort: 3000
      minReplicas: 1
      maxReplicas: 10
```

---

## Hooks Configuration

### Hook Events

Available lifecycle events:
- `preProvision` - Before infrastructure provisioning
- `postProvision` - After infrastructure provisioning
- `preDeploy` - Before application deployment
- `postDeploy` - After application deployment
- `preDown` - Before tearing down resources
- `postDown` - After tearing down resources
- `prePackage` - Before packaging application
- `postPackage` - After packaging application

### Hook Fields

#### run (required)
**Type:** `string`
**Description:** Command or script to execute
**Example:**
```yaml
hooks:
  postDeploy:
    run: npm run migrate
```

#### shell (optional)
**Type:** `string`
**Description:** Shell to use for execution
**Default:** Platform default (`sh` on Linux/macOS, `cmd` on Windows)
**Valid Values:** `sh`, `bash`, `pwsh`, `cmd`
**Example:**
```yaml
hooks:
  postProvision:
    run: ./scripts/setup.sh
    shell: bash
```

#### continueOnError (optional)
**Type:** `boolean`
**Description:** Whether to continue deployment if hook fails
**Default:** `false`
**Example:**
```yaml
hooks:
  postDeploy:
    run: npm run test:smoke
    continueOnError: true
```

#### interactive (optional)
**Type:** `boolean`
**Description:** Whether hook requires user interaction
**Default:** `false`
**Example:**
```yaml
hooks:
  preProvision:
    run: ./scripts/confirm.sh
    interactive: true
```

#### windows (optional)
**Type:** `object`
**Description:** Windows-specific hook override
**Example:**
```yaml
hooks:
  postDeploy:
    run: ./scripts/deploy.sh
    windows:
      run: .\scripts\deploy.ps1
      shell: pwsh
```

#### posix (optional)
**Type:** `object`
**Description:** Linux/macOS-specific hook override
**Example:**
```yaml
hooks:
  postDeploy:
    run: .\scripts\deploy.ps1
    posix:
      run: ./scripts/deploy.sh
      shell: bash
```

---

## Complete Example

```yaml
# Project name
name: todo-app

# Template metadata
metadata:
  template: azure-samples/todo-app@1.0.0

# Service definitions
services:
  # Frontend web app
  web:
    language: typescript
    host: staticwebapp
    project: ./src/web
    dist: ./build

  # Backend API
  api:
    language: python
    host: containerapp
    project: ./src/api
    docker:
      path: ./src/api/Dockerfile
      context: ./src/api
    config:
      exposedPort: 8000
      minReplicas: 1
      maxReplicas: 5

  # Background worker
  worker:
    language: python
    host: function
    project: ./src/worker

# Lifecycle hooks
hooks:
  # Validate before provisioning
  preProvision:
    run: ./scripts/validate-prerequisites.sh
    shell: bash
    continueOnError: false

  # Configure database after provisioning
  postProvision:
    run: ./scripts/setup-database.sh
    shell: bash

  # Run tests before deployment
  preDeploy:
    run: npm test
    shell: sh
    continueOnError: false

  # Run migrations and smoke tests after deployment
  postDeploy:
    run: |
      npm run db:migrate
      npm run test:smoke
    shell: sh
    continueOnError: false
    windows:
      run: |
        npm run db:migrate
        npm run test:smoke
      shell: pwsh
```

---

## Environment Variable Substitution

azure.yaml supports environment variable substitution using `${VAR_NAME}` syntax:

```yaml
name: ${PROJECT_NAME}

services:
  api:
    project: ${API_PROJECT_PATH}
    config:
      port: ${API_PORT}
```

Variables can be set via:
```bash
azd env set PROJECT_NAME my-app
azd env set API_PORT 3000
```

---

## Validation

### Required Fields Checklist

- [ ] `name` is defined
- [ ] `services` section exists
- [ ] Each service has `language`, `host`, and `project`
- [ ] All `project` paths exist
- [ ] Docker configuration present for container-based hosts
- [ ] Hook scripts exist and are executable
- [ ] Hook event names are valid

### Common Mistakes

**Missing required fields:**
```yaml
# ❌ Missing language
services:
  api:
    host: appservice
    project: ./src/api

# ✅ Correct
services:
  api:
    language: python
    host: appservice
    project: ./src/api
```

**Invalid host type:**
```yaml
# ❌ Invalid host
services:
  api:
    host: webapp  # Should be 'appservice'

# ✅ Correct
services:
  api:
    host: appservice
```

**Missing docker config for Container Apps:**
```yaml
# ❌ Container Apps require docker config
services:
  api:
    language: python
    host: containerapp
    project: ./src/api

# ✅ Correct
services:
  api:
    language: python
    host: containerapp
    project: ./src/api
    docker:
      path: ./Dockerfile
      context: ./src/api
```

**Invalid project path:**
```yaml
# ❌ Path doesn't exist
services:
  api:
    project: ./src/nonexistent

# ✅ Correct - verify path exists
services:
  api:
    project: ./src/api  # Ensure this directory exists
```

---

## Additional Resources

- Official azd documentation: https://learn.microsoft.com/azure/developer/azure-developer-cli/
- Template samples: https://github.com/Azure-Samples
- Azure service documentation for host types
