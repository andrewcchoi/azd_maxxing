---
name: azd-debugging
description: This skill should be used when the user asks about "deployment failed", "azd error", "provision failed", "why did my deploy fail", "azd not working", mentions error codes, or discusses troubleshooting Azure Developer CLI issues.
version: 1.0.0
---

# Azure Developer CLI Debugging

## Overview

This skill provides systematic troubleshooting guidance for Azure Developer CLI (azd) deployment failures, errors, and issues.

**See also:** [Troubleshooting Guide](../../docs/troubleshooting.md) for comprehensive troubleshooting documentation with solutions, diagnostic commands, and source links.

## When This Skill Applies

- User reports deployment, provisioning, or azd command failures
- Error messages or codes from azd operations
- Questions about "why did X fail" or "what's wrong with my deployment"
- Requests to debug, troubleshoot, or investigate azd issues

## Debugging Workflow

### Step 1: Gather Diagnostic Information

**Essential commands to run:**
```bash
azd version                      # Check azd version
azd auth login --check-status    # Verify authentication
azd env list                     # List environments
azd show                         # Show current deployment state
```

**Essential files to read:**
- `azure.yaml` - Service and hook definitions
- `.azure/<env-name>/.env` - Environment configuration
- `.azure/<env-name>/config.json` - Environment metadata
- `infra/` - Infrastructure code (Bicep or Terraform)

### Step 2: Identify Failure Category

**Authentication Issues:**
- Symptoms: "not logged in", "authentication failed", "unauthorized"
- Solutions: `azd auth login`, verify Azure subscription access
- Check: `az account show` to verify active subscription

**Provisioning Failures:**
- Symptoms: Infrastructure creation fails, resource errors, "deployment failed"
- Common causes:
  - Resource naming conflicts (names must be globally unique)
  - Quota/limit exceeded in subscription
  - Invalid parameters in Bicep/Terraform
  - Missing dependencies between resources
- Diagnostics: Review error output, check Azure Activity Log

**Deployment Failures:**
- Symptoms: App deployment fails after infrastructure succeeds
- Common causes:
  - Application build errors
  - Container registry authentication
  - Missing environment variables
  - Application startup failures
- Diagnostics: Check app logs with `az webapp log tail` or container logs

**Hook Failures:**
- Symptoms: "preProvision failed", "postDeploy failed"
- Common causes: Script errors, missing dependencies, permission issues
- Diagnostics: Review hook script output, check script permissions

**Configuration Issues:**
- Symptoms: "service not found", "invalid azure.yaml"
- Common causes: Malformed YAML, missing service definitions
- Diagnostics: Validate `azure.yaml` syntax, check service paths

### Step 3: Common Error Patterns & Solutions

| Error Pattern | Root Cause | Fix |
|---------------|------------|-----|
| ResourceNotFound | Resource doesn't exist or wrong name | Verify resource names in infra code |
| InvalidTemplateDeployment | Bicep/Terraform syntax error | Run `az bicep build` or `terraform validate` |
| QuotaExceeded | Subscription limit reached | Request quota increase or use different region |
| AuthorizationFailed | Missing RBAC permissions | Add Contributor/Owner role to subscription |
| ResourceGroupNotFound | RG doesn't exist or wrong name | Check `AZURE_RESOURCE_GROUP` env variable |
| ConflictError | Resource already exists with different config | Delete existing resource or change name |

### Step 4: Systematic Investigation

**For infrastructure issues:**
1. Read `infra/main.bicep` or `infra/main.tf`
2. Check parameter files for invalid values
3. Validate resource dependencies (order matters)
4. Verify resource naming conventions (lowercase, unique)
5. Check region availability for resources

**For application issues:**
1. Verify application builds locally
2. Check Dockerfile if using containers
3. Review application logs post-deployment
4. Verify environment variables are set correctly
5. Check application startup logs

**For environment issues:**
1. List all environments: `azd env list`
2. Check environment variables: `azd env get-values`
3. Verify environment files in `.azure/<env>/`
4. Ensure required variables are set

### Step 5: Provide Clear Fixes

Always structure debugging results as:

**Diagnosis:**
What went wrong and where in the deployment process

**Root Cause:**
Technical explanation of why it failed

**Fix:**
Numbered steps with specific commands:
```
1. [Specific action]
2. [Command to run]
3. [Verification step]
```

**Prevention:**
How to avoid this issue in future deployments

## Advanced Debugging Techniques

**Use preview mode to test changes:**
```bash
azd provision --preview    # Dry-run infrastructure changes
```

**Check Azure Activity Log for detailed errors:**
```bash
az monitor activity-log list --resource-group <rg-name> --max-events 20
```

**Validate infrastructure code independently:**
```bash
# For Bicep
cd infra && az bicep build --file main.bicep

# For Terraform
cd infra && terraform init && terraform validate
```

**Debug with increased verbosity:**
```bash
azd up --debug    # Shows detailed execution logs
```

## When to Escalate

Suggest the deployment-debugger agent for:
- Complex multi-service failures
- Need to analyze multiple log files
- Cross-referencing Azure documentation
- Systematic investigation required

Suggest other plugins for:
- Deep Bicep authoring → bicep-maxxing plugin
- Deep Terraform work → terraform-maxxing plugin

## Reference Files

For specific error code details and solutions, refer to:
- `references/common-errors.md` - Catalog of frequent errors and fixes
