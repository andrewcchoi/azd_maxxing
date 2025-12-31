# Common Azure Developer CLI Errors

A reference catalog of frequent azd errors, their causes, and solutions.

## Authentication & Authorization

### Error: "ERROR: not logged in, run `azd auth login` to login"
**Cause:** Not authenticated with Azure
**Fix:**
```bash
azd auth login
```

### Error: "AuthorizationFailed"
**Cause:** Insufficient permissions in Azure subscription
**Fix:**
1. Verify you have Contributor or Owner role
2. Check role assignments: `az role assignment list --assignee <your-email>`
3. Request proper permissions from subscription admin

### Error: "SubscriptionNotFound"
**Cause:** Invalid or inaccessible subscription ID
**Fix:**
```bash
az account list --output table
azd env set AZURE_SUBSCRIPTION_ID <correct-subscription-id>
```

## Provisioning Failures

### Error: "ResourceNotFound"
**Cause:** Referencing a resource that doesn't exist
**Fix:**
1. Check resource names in infrastructure code
2. Verify resource dependencies (parent resources must exist first)
3. Check for typos in resource references

### Error: "InvalidTemplateDeployment"
**Cause:** Bicep/Terraform syntax errors or invalid parameters
**Fix:**
```bash
# For Bicep
cd infra && az bicep build --file main.bicep

# For Terraform
cd infra && terraform validate
```

### Error: "ConflictError: Resource already exists"
**Cause:** Resource name conflicts with existing resource
**Fix:**
1. Use unique resource names (add suffix/prefix)
2. Delete conflicting resource if safe: `az resource delete --ids <resource-id>`
3. Update naming pattern in infra code

### Error: "QuotaExceeded"
**Cause:** Subscription quota limits reached
**Fix:**
1. Check current usage: `az vm list-usage --location <region>`
2. Request quota increase via Azure portal
3. Use different region with available quota
4. Clean up unused resources

### Error: "ResourceGroupNotFound"
**Cause:** Resource group doesn't exist or wrong name
**Fix:**
```bash
azd env get-values  # Check AZURE_RESOURCE_GROUP
az group create --name <rg-name> --location <location>
```

### Error: "LocationNotAvailableForResourceType"
**Cause:** Service not available in selected region
**Fix:**
1. Check service availability: `az provider show --namespace Microsoft.Web --query "resourceTypes[?resourceType=='sites'].locations"`
2. Update `AZURE_LOCATION` environment variable
3. Choose a supported region

### Error: "StorageAccountAlreadyTaken"
**Cause:** Storage account names must be globally unique
**Fix:**
1. Add random suffix to storage account names
2. Use environment-specific prefixes
3. Example: `{AZURE_ENV_NAME}-storage-${uniqueString(resourceGroup().id)}`

## Deployment Failures

### Error: "Docker build failed"
**Cause:** Application build errors in Dockerfile
**Fix:**
1. Test Docker build locally: `docker build -t test .`
2. Check Dockerfile syntax and dependencies
3. Review application build logs

### Error: "Container registry authentication failed"
**Cause:** Cannot push to Azure Container Registry
**Fix:**
```bash
az acr login --name <registry-name>
```

### Error: "Application failed to start"
**Cause:** Runtime errors in deployed application
**Fix:**
1. Check application logs: `az webapp log tail --name <app-name> --resource-group <rg-name>`
2. Verify environment variables are set correctly
3. Check application dependencies and startup command

### Error: "Health check failed"
**Cause:** Application not responding on expected port
**Fix:**
1. Verify application listens on correct port (usually from `PORT` env var)
2. Check health check endpoint configuration
3. Review application startup logs

## Hook Failures

### Error: "preProvision hook failed"
**Cause:** Script error in pre-provisioning hook
**Fix:**
1. Review hook script in `azure.yaml`
2. Test script locally: `bash <script-path>`
3. Check script permissions: `chmod +x <script-path>`
4. Verify all dependencies are available

### Error: "postDeploy hook failed"
**Cause:** Script error in post-deployment hook
**Fix:**
1. Review error output from hook execution
2. Check if hook expects environment variables
3. Verify script has necessary permissions
4. Test independently of azd

## Configuration Issues

### Error: "invalid azure.yaml"
**Cause:** Malformed YAML syntax
**Fix:**
1. Validate YAML syntax with online validator
2. Check indentation (use spaces, not tabs)
3. Verify all required fields are present

### Error: "service '<name>' not found"
**Cause:** Service definition missing or misconfigured
**Fix:**
1. Check `services` section in `azure.yaml`
2. Verify service name matches directory structure
3. Ensure service paths are correct

### Error: "environment '<name>' not found"
**Cause:** Environment doesn't exist
**Fix:**
```bash
azd env list                    # List available environments
azd env new <env-name>         # Create new environment
azd env select <env-name>      # Select existing environment
```

## Infrastructure Errors (Bicep)

### Error: "Cyclic dependency detected"
**Cause:** Resources have circular dependencies
**Fix:**
1. Review resource dependency graph
2. Use `dependsOn` explicitly when needed
3. Break circular dependencies by restructuring

### Error: "Parameter '<name>' is required"
**Cause:** Missing parameter value
**Fix:**
1. Check `main.parameters.json` file
2. Set as environment variable: `azd env set <PARAM_NAME> <value>`
3. Add default value in Bicep if appropriate

### Error: "InvalidSku"
**Cause:** SKU not available in region or for resource type
**Fix:**
1. Check available SKUs: `az vm list-skus --location <region>`
2. Use supported SKU for your region
3. Update parameter in infra code

## Network & Connectivity

### Error: "Cannot reach Azure services"
**Cause:** Network connectivity issues
**Fix:**
1. Check internet connection
2. Verify corporate firewall/proxy settings
3. Check Azure service health: https://status.azure.com

### Error: "VirtualNetworkGatewayCannotUseStandardPublicIP"
**Cause:** Incompatible public IP SKU for VPN gateway
**Fix:**
1. Use Basic SKU public IP for VPN gateways
2. Update infrastructure code with correct SKU

## Environment Variable Issues

### Error: "Required environment variable not set"
**Cause:** Missing configuration
**Fix:**
```bash
azd env get-values              # List current variables
azd env set <KEY> <value>       # Set missing variable
```

### Error: "Invalid environment variable value"
**Cause:** Malformed or incorrect value
**Fix:**
1. Check value format requirements
2. Verify case sensitivity
3. Remove quotes if not needed

## General Debugging Commands

```bash
# View detailed logs
azd up --debug

# Dry-run infrastructure changes
azd provision --preview

# View environment configuration
azd env get-values

# Check Azure activity logs
az monitor activity-log list --resource-group <rg> --max-events 20

# View service endpoint
azd show --output json
```

## Next Steps

- For complex issues, use the deployment-debugger agent
- For infrastructure deep-dives, consider bicep-maxxing or terraform-maxxing plugins
- Check Azure documentation for service-specific errors
- Review azd GitHub issues: https://github.com/Azure/azure-dev
