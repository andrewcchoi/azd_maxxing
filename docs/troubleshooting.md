# Azure Developer CLI Troubleshooting Guide

Comprehensive troubleshooting guide for Azure Developer CLI (azd) with solutions for common issues, diagnostic commands, and links to community resources.

## Table of Contents

- [Quick Diagnostics](#quick-diagnostics)
- [Installation Issues](#installation-issues)
- [Authentication Errors](#authentication-errors)
- [Provisioning Failures](#provisioning-failures)
- [Deployment Errors](#deployment-errors)
- [Configuration Issues](#configuration-issues)
- [Hook Failures](#hook-failures)
- [Environment Variable Issues](#environment-variable-issues)
- [Network & Connectivity](#network--connectivity)
- [CI/CD Pipeline Issues](#cicd-pipeline-issues)
- [Debug Mode & Diagnostics](#debug-mode--diagnostics)
- [Getting Help](#getting-help)
- [Sources](#sources)

---

## Quick Diagnostics

### Essential Diagnostic Commands

Run these commands to gather diagnostic information:

```bash
# Check azd version
azd version

# Show current project status
azd show

# List environments
azd env list

# Get all environment variables
azd env get-values

# Check Azure authentication status
azd auth login --check-status

# Run with debug output
azd up --debug
```

### Quick Checklist

Before troubleshooting, verify:

- [ ] azd is installed and in PATH
- [ ] You're logged in: `azd auth login --check-status`
- [ ] You're in an azd project directory (azure.yaml exists)
- [ ] Azure subscription has required permissions
- [ ] Service quotas not exceeded
- [ ] Infrastructure code (Bicep/Terraform) is valid

### When to Escalate

Escalate to GitHub Issues if:
- Bug in azd CLI itself
- Feature request
- Documentation error
- Security vulnerability

Use GitHub Discussions for:
- How-to questions
- Best practices
- Architecture advice
- Template feedback

---

## Installation Issues

### Command Not Found

**Symptoms:**
```bash
$ azd version
bash: azd: command not found
```

**Causes:**
- Installation didn't complete
- Shell not restarted after installation
- PATH not updated
- Binary not in expected location

**Solutions:**

**For Linux/macOS:**
```bash
# Reinstall azd
curl -fsSL https://aka.ms/install-azd.sh | bash

# Restart shell
exec $SHELL

# Verify installation
which azd
azd version
```

**For Windows (PowerShell):**
```powershell
# Reinstall azd
powershell -ex AllSigned -c "Invoke-RestMethod 'https://aka.ms/install-azd.ps1' | Invoke-Expression"

# Restart PowerShell
# Verify installation
Get-Command azd
azd version
```

**For WSL (Windows Subsystem for Linux):**
- Ensure you're running installation inside WSL, not Windows
- Check PATH: `echo $PATH | grep azd`

---

### Version Conflicts

**Symptoms:**
- Old azd version causing compatibility issues
- Features not available

**Solution:**

```bash
# Check current version
azd version

# Upgrade to latest
# Linux/macOS
curl -fsSL https://aka.ms/install-azd.sh | bash

# Windows
winget upgrade microsoft.azd

# Verify upgrade
azd version
```

**Note:** Always use the latest stable version for best compatibility.

---

### Winget Installation Errors

**Reference:** [GitHub Issue #1796](https://github.com/Azure/azure-dev/issues/1796)

**Symptoms:**
```
Failed to install package microsoft.azd
```

**Alternative Installation Methods:**

**Option 1: Use PowerShell script**
```powershell
powershell -ex AllSigned -c "Invoke-RestMethod 'https://aka.ms/install-azd.ps1' | Invoke-Expression"
```

**Option 2: Use Chocolatey**
```powershell
choco install azd
```

**Option 3: Manual installation**
1. Download from [GitHub Releases](https://github.com/Azure/azure-dev/releases)
2. Extract and add to PATH manually

---

## Authentication Errors

### Login Failures

**Symptoms:**
```
ERROR: not logged in, run `azd auth login`
```

**Solution:**

```bash
# Standard browser-based login
azd auth login

# Device code flow (if browser doesn't open)
azd auth login --use-device-code

# Service principal login (CI/CD)
azd auth login --client-id <id> --client-secret <secret> --tenant-id <tenant>
```

**Browser doesn't open:**
- Manually visit the URL shown in terminal
- Complete authentication in browser
- Return to terminal

**Multiple Azure accounts:**
```bash
# Login and select subscription
azd auth login

# List subscriptions
az account list --output table

# Set default subscription
azd env set AZURE_SUBSCRIPTION_ID <subscription-id>
```

---

### Token Expiration

**Symptoms:**
```
ERROR: authentication token expired
```

**Solution:**

```bash
# Logout and login again
azd auth logout
azd auth login

# Verify authentication
azd auth login --check-status
```

**Recommendation:** Tokens typically last 90 days. Re-authenticate when prompted.

---

### Codespaces Authentication

**Reference:** [Microsoft Learn: Troubleshooting](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/troubleshoot)

**Symptoms:**
- Authentication fails in GitHub Codespaces
- Browser doesn't open for sign-in

**Solution:**

Add to Dockerfile or devcontainer.json postCreateCommand:

```dockerfile
# In Dockerfile
RUN sudo apt-get update && sudo apt-get install -y xdg-utils
```

```json
// In .devcontainer/devcontainer.json
{
  "postCreateCommand": "sudo apt-get update && sudo apt-get install -y xdg-utils"
}
```

**Why:** `xdg-utils` package enables browser opening in Codespaces.

---

## Provisioning Failures

### Resource Quota Exceeded

**Symptoms:**
```
ERROR: Operation results in exceeding quota limits of Core
```

**Solution:**

**Step 1: Identify quota limits**
```bash
# Check Azure CLI quotas
az vm list-usage --location eastus --output table
```

**Step 2: Try different region**
```bash
# Set different location
azd env set AZURE_LOCATION westus2

# Reprovision
azd provision
```

**Step 3: Request quota increase**
1. Visit [Azure Portal](https://portal.azure.com)
2. Navigate to Subscriptions → Usage + quotas
3. Select quota and request increase
4. Wait for approval (usually minutes to hours)

**Common quota issues:**
- vCPUs for VMs
- Public IP addresses
- Storage accounts

---

### Permission Denied

**Symptoms:**
```
ERROR: Principal does not have authorization to perform action
```

**Required Permissions:**
- Subscription Contributor (minimum)
- Resource Group Owner (recommended)
- Specific resource provider permissions

**Solution:**

```bash
# Check your role assignments
az role assignment list --assignee <your-email> --output table

# If insufficient, request access from subscription owner
```

**For CI/CD:**
- Use service principal with Contributor role
- Scope to specific resource group if possible
- Configure federated credentials (GitHub Actions)

---

### Bicep Compilation Errors

**Reference:** [Microsoft Learn: Common Deployment Errors](https://learn.microsoft.com/en-us/azure/azure-resource-manager/troubleshooting/common-deployment-errors)

**Auto-fix:** azd automatically installs Bicep CLI as of v0.2.0-beta.1+

**Common Errors:**

#### Syntax Error
```
ERROR: Expected a parameter or type declaration
```

**Solution:** Check Bicep syntax
```bicep
// Common issues:
// - Missing or extra braces
// - Incorrect parameter types
// - Invalid resource names
```

#### Module Not Found
```
ERROR: Unable to restore module reference
```

**Solution:**
```bash
# Clear Bicep cache
rm -rf ~/.azure/bicep

# Rebuild
azd provision
```

#### Parameter Validation
```
ERROR: Value must be between 1 and 100
```

**Solution:** Check `infra/main.parameters.json` or `azure.yaml` parameters.

---

### Terraform State Issues

**Symptoms:**
```
ERROR: Error acquiring the state lock
```

**Solutions:**

**State lock (safe):**
```bash
# Wait for other operation to complete
# Or force unlock (if operation truly abandoned)
terraform force-unlock <lock-id>
```

**Backend configuration:**
```bash
# Verify backend is configured
cat infra/providers.tf

# Initialize backend
terraform init -backend-config="key=<env-name>.tfstate"
```

**State corruption:**
```bash
# Backup state
terraform state pull > backup.tfstate

# Restore if needed
terraform state push backup.tfstate
```

**Reference:** [Terraform State in Azure Storage](https://learn.microsoft.com/en-us/azure/developer/terraform/store-state-in-azure-storage)

---

## Deployment Errors

### Build Failures

**Language-specific issues:**

#### Node.js
```bash
ERROR: npm ERR! code ENOENT
```

**Solution:**
```bash
# Clear npm cache
npm cache clean --force

# Delete node_modules and reinstall
rm -rf node_modules package-lock.json
npm install

# Use specific Node version
nvm use 18
```

#### Python
```bash
ERROR: Could not find a version that satisfies the requirement
```

**Solution:**
```bash
# Use uv for faster resolution
uv pip install -r requirements.txt

# Or upgrade pip
pip install --upgrade pip
pip install -r requirements.txt

# Check Python version
python --version  # Should be 3.8+
```

#### .NET
```bash
ERROR: error NU1102: Unable to find package
```

**Solution:**
```bash
# Restore packages
dotnet restore

# Clear NuGet cache
dotnet nuget locals all --clear

# Verify SDK version
dotnet --version
```

#### Java
```bash
ERROR: Failed to execute goal
```

**Solution:**
```bash
# Use Maven wrapper
./mvnw clean install

# Verify Java version
java -version  # Should be 17+

# Clear Maven cache
rm -rf ~/.m2/repository
```

---

### Container Issues

**Dockerfile Problems:**

```bash
ERROR: failed to solve: process "/bin/sh -c npm install" did not complete
```

**Solutions:**

1. **Multi-stage builds:** Use smaller base images
```dockerfile
# Good practice
FROM node:18-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
```

2. **Cache dependencies:**
```dockerfile
# Copy package files first (better caching)
COPY package*.json ./
RUN npm install
COPY . .
```

3. **Check .dockerignore:**
```
node_modules
.git
.env
```

---

### Registry Authentication

**Symptoms:**
```
ERROR: unauthorized: authentication required
```

**Solution:**

```bash
# Azure Container Registry
az acr login --name <registry-name>

# Docker Hub
docker login

# Verify credentials
cat ~/.docker/config.json
```

**For CI/CD:**
- Use managed identity
- Configure registry credentials in GitHub secrets
- Use `az acr login` in pipeline

---

### App Service Issues

#### Startup Failures

**Symptoms:**
- Application doesn't start
- Container exits immediately
- HTTP 502/503 errors

**Diagnostic Commands:**

```bash
# View app service logs
az webapp log tail --name <app-name> --resource-group <rg-name>

# SSH into container (Linux App Service)
az webapp ssh --name <app-name> --resource-group <rg-name>

# Check startup command
az webapp config show --name <app-name> --resource-group <rg-name>
```

**Common Causes:**
1. **Wrong port:** App Service expects port from `PORT` environment variable
```javascript
// Node.js - always use PORT env var
const port = process.env.PORT || 3000;
```

2. **Missing dependencies:** Check requirements.txt, package.json complete

3. **Startup command incorrect:**
```bash
# Configure startup command
az webapp config set --startup-file "gunicorn app:app" \
  --name <app-name> --resource-group <rg-name>
```

#### Health Check Timeouts

**Symptoms:**
```
Container didn't respond to HTTP pings on port 8080
```

**Solution:**

1. **Configure health check path:**
```bash
az webapp config set --name <app-name> --resource-group <rg-name> \
  --http20-enabled true \
  --health-check-path "/health"
```

2. **Add health endpoint:**
```javascript
// Express.js
app.get('/health', (req, res) => res.sendStatus(200));
```

3. **Increase timeout:**
- Navigate to Azure Portal
- App Service → Configuration → General settings
- Increase Health check timeout

---

## Configuration Issues

### azure.yaml Errors

**Schema validation:**

```bash
ERROR: azure.yaml is invalid
```

**Solution:**

1. **Validate against schema:**
```bash
# Download schema
curl -o azure.yaml.schema.json https://aka.ms/azure.yaml.json

# Validate (using VS Code or online validator)
```

2. **Common issues:**
```yaml
# Missing required fields
name: my-app  # REQUIRED
services:     # REQUIRED
  api:
    language: js   # Valid: js, py, csharp, java, etc.
    host: appservice
    project: ./src/api
```

**Reference:** [azure.yaml Schema](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/azd-schema)

---

### Environment Variable Problems

**Reference:** [GitHub Discussions - Common Issue](https://github.com/Azure/azure-dev/discussions)

**Symptoms:**
- Variables not reaching deployed application
- Empty environment variables

**Solution:**

**Step 1: Set variables correctly**
```bash
# Set variable
azd env set DATABASE_URL "mongodb://..."

# Verify it's set
azd env get-values | grep DATABASE_URL
```

**Step 2: Access in application**
```javascript
// Node.js
const dbUrl = process.env.DATABASE_URL;
```

```python
# Python
import os
db_url = os.getenv('DATABASE_URL')
```

**Step 3: Check infrastructure outputs**

Variables from infrastructure outputs automatically become environment variables:

```bicep
// infra/main.bicep
output API_URL string = apiApp.properties.defaultHostName
```

This becomes `API_URL` environment variable in all services.

---

## Hook Failures

### Pre/Post Hook Issues

**Reference:** [GitHub Discussions - Deprecated Hooks](https://github.com/Azure/azure-dev/discussions)

**Symptoms:**
```
WARNING: preinit and postinit hooks are deprecated
```

**Solution:**

Use current hook types in `azure.yaml`:

```yaml
hooks:
  preprovision:
    run: echo "Before provisioning"

  postdeploy:
    run: npm run db:migrate
    shell: sh
```

**Available hooks:**
- `preprovision` / `postprovision`
- `predeploy` / `postdeploy`
- `prerestore` / `postrestore`

**Debugging hooks:**
```bash
# Run with debug output
azd up --debug

# Check hook logs
cat .azure/<env>/hooks.log
```

---

### Script Execution Errors

**Symptoms:**
```
ERROR: hook script exited with code 1
```

**Solutions:**

1. **Make scripts executable:**
```bash
chmod +x scripts/setup.sh
```

2. **Use correct shebang:**
```bash
#!/bin/bash
# or
#!/bin/sh
```

3. **Specify shell in azure.yaml:**
```yaml
hooks:
  postdeploy:
    run: ./scripts/migrate.sh
    shell: bash  # or sh, pwsh, cmd
```

4. **Debug script:**
```bash
# Test script independently
bash -x scripts/migrate.sh
```

---

## Environment Variable Issues

### Setting Variables Correctly

```bash
# Set variable for current environment
azd env set KEY value

# Set multi-line variable
azd env set PRIVATE_KEY "$(cat key.pem)"

# View all variables
azd env get-values

# Unset variable
azd env set KEY ""
```

### Accessing Infrastructure Outputs

**In Bicep:**
```bicep
output COSMOS_CONNECTION_STRING string = cosmosAccount.listConnectionStrings().connectionStrings[0].connectionString
```

**In application:**
```javascript
const connectionString = process.env.COSMOS_CONNECTION_STRING;
```

**Debugging:**
```bash
# Check what outputs were created
azd env get-values | grep COSMOS
```

---

## Network & Connectivity

### Firewall Issues

**Symptoms:**
```
ERROR: Client IP address is not allowed to access the server
```

**Solution:**

```bash
# Add your IP to firewall
az sql server firewall-rule create \
  --resource-group <rg> \
  --server <server> \
  --name AllowMyIP \
  --start-ip-address <your-ip> \
  --end-ip-address <your-ip>
```

**For Container Apps:**
- Configure ingress settings
- Check security groups
- Verify service-to-service communication

---

### VNet Integration

**Symptoms:**
- App cannot reach private resources
- Connection timeouts

**Solution:**

1. **Verify VNet integration:**
```bash
az webapp vnet-integration list \
  --name <app-name> \
  --resource-group <rg>
```

2. **Configure private DNS:**
- Set up private DNS zone
- Link to VNet
- Configure DNS resolution

---

## CI/CD Pipeline Issues

### GitHub Actions

**Secrets Configuration:**

Required secrets:
- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`
- `AZURE_SUBSCRIPTION_ID`

**For federated credentials (recommended):**

```bash
# Configure pipeline
azd pipeline config

# Creates:
# - Service principal
# - Federated credential
# - GitHub secrets
```

**Manual setup:**

```yaml
# .github/workflows/azure-dev.yml
- name: Log in to Azure
  uses: azure/login@v1
  with:
    client-id: ${{ secrets.AZURE_CLIENT_ID }}
    tenant-id: ${{ secrets.AZURE_TENANT_ID }}
    subscription-id: ${{ secrets.AZURE_SUBSCRIPTION_ID }}
```

**Reference:** [GitHub OIDC Security Hardening](https://docs.github.com/actions/deployment/security-hardening-your-deployments/about-security-hardening-with-openid-connect)

---

### Azure DevOps

**Service Connection Setup:**

1. Create service connection in Azure DevOps
2. Use service principal or managed identity
3. Configure pipeline variables

```yaml
# azure-pipelines.yml
variables:
  azureSubscription: 'service-connection-name'

steps:
- task: AzureCLI@2
  inputs:
    azureSubscription: $(azureSubscription)
    scriptType: 'bash'
    scriptLocation: 'inlineScript'
    inlineScript: 'azd up'
```

---

## Debug Mode & Diagnostics

### Enable Debug Output

```bash
# Full debug output
azd up --debug

# Save debug output to file
azd up --debug 2>&1 | tee debug.log
```

### Log Locations

**azd logs:**
- Linux/macOS: `~/.azd/logs/`
- Windows: `%USERPROFILE%\.azd\logs\`

**Environment state:**
- `.azure/<env-name>/`

**Infrastructure logs:**
- Azure Portal → Resource Group → Deployments

### Analyze Verbose Output

Debug output includes:
- HTTP requests to Azure APIs
- Bicep/Terraform execution
- Hook script output
- Environment variable resolution
- File operations

**Look for:**
- Error messages with stack traces
- Failed API calls
- Resource creation failures
- Timing information

---

## Getting Help

### Primary Support Channels

**GitHub Discussions** (Recommended)
- URL: https://github.com/Azure/azure-dev/discussions
- Purpose: Questions, how-to, best practices
- Response time: Community-driven

**GitHub Issues**
- URL: https://github.com/Azure/azure-dev/issues
- Purpose: Bug reports, feature requests
- Use issue templates provided

**Microsoft Q&A**
- URL: https://learn.microsoft.com/answers/questions/
- Tag: `azure-developer-cli`
- Official Microsoft support

### Note on Stack Overflow

**Limited azd presence on Stack Overflow.** The azd community primarily uses:
1. GitHub Discussions (for questions)
2. GitHub Issues (for bugs)
3. Microsoft Q&A (for official support)

### Before Asking for Help

Include this information:
1. **azd version:** `azd version`
2. **Operating system:** Windows/macOS/Linux
3. **Template used:** e.g., `todo-nodejs-mongo`
4. **Error message:** Full error output
5. **Steps to reproduce:** What commands were run
6. **Debug output:** `azd up --debug` output (redact secrets)

### Common Discussion Topics

Based on [GitHub Discussions analysis](https://github.com/Azure/azure-dev/discussions):

**Popular questions:**
- Multi-environment workflows
- Layer-specific hooks configuration
- Environment variable handling
- Vite --mode flag support
- Splitting azd in CI/CD pipelines

**Deprecations:**
- `preinit`/`postinit` hooks (use current hook types)
- `azure-dev-cli-apps` container image (July 2025)

---

## Sources

### Official Documentation

- [Azure Developer CLI Troubleshooting Guide](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/troubleshoot)
- [Debug with VS Code](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/debug?pivots=ide-vs-code)
- [Debug with Visual Studio](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/debug?pivots=ide-vs)
- [Common Azure Deployment Errors](https://learn.microsoft.com/en-us/azure/azure-resource-manager/troubleshooting/common-deployment-errors)
- [Cloud Shell Troubleshooting](https://learn.microsoft.com/en-us/azure/cloud-shell/troubleshooting#you-cant-run-the-docker-daemon)

### GitHub Resources

- [Azure/azure-dev Discussions](https://github.com/Azure/azure-dev/discussions)
- [Azure/azure-dev Issues](https://github.com/Azure/azure-dev/issues)
- [Issue #1796 - Winget Installation](https://github.com/Azure/azure-dev/issues/1796)

### Infrastructure Guides

- [Terraform State in Azure Storage](https://learn.microsoft.com/en-us/azure/developer/terraform/store-state-in-azure-storage)
- [Bicep Overview](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/overview)

### Related Documentation

- [Getting Started Guide](getting-started.md) - First deployment walkthrough
- [Template Repository](template-repository.md) - All azd templates
- [Language Guides](language-guides.md) - Language-specific guidance
- [Comprehensive Guide](comprehensive-guide.md) - Complete azd reference

---

*This troubleshooting guide is part of the azd-maxxing Claude Code plugin. For additional resources, see [azd-links.md](../azd-links.md).*
