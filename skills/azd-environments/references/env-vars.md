# Azure Developer CLI Environment Variables Reference

Complete reference of environment variables used by azd, infrastructure templates, and applications.

## Variable Categories

- [azd Built-in Variables](#azd-built-in-variables)
- [Azure Service Variables](#azure-service-variables)
- [Infrastructure Outputs](#infrastructure-outputs)
- [Custom Application Variables](#custom-application-variables)
- [CI/CD Variables](#cicd-variables)

---

## azd Built-in Variables

These variables are automatically managed by azd:

### AZURE_ENV_NAME
**Type:** String
**Set by:** `azd env new <name>`
**Description:** The name of the current environment
**Example:** `dev`, `staging`, `prod`
**Usage in infrastructure:**
```bicep
param environmentName string = readEnvironmentVariable('AZURE_ENV_NAME')

resource rg 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: 'rg-${environmentName}'
  location: location
}
```

### AZURE_LOCATION
**Type:** String
**Set by:** `azd env set AZURE_LOCATION <region>`
**Description:** Azure region for resource deployment
**Example:** `eastus2`, `westus2`, `centralus`
**Common values:**
- `eastus`, `eastus2` - East US
- `westus`, `westus2`, `westus3` - West US
- `centralus` - Central US
- `northeurope`, `westeurope` - Europe
- `southeastasia`, `eastasia` - Asia

**Usage:**
```bicep
param location string = readEnvironmentVariable('AZURE_LOCATION', 'eastus2')
```

### AZURE_SUBSCRIPTION_ID
**Type:** GUID
**Set by:** `azd env set AZURE_SUBSCRIPTION_ID <id>`
**Description:** Target Azure subscription ID
**Example:** `12345678-1234-1234-1234-123456789012`
**How to find:**
```bash
az account list --output table
az account show --query id -o tsv
```

### AZURE_RESOURCE_GROUP
**Type:** String
**Set by:** azd (auto-generated) or manually
**Description:** Resource group name for environment
**Default pattern:** `rg-${AZURE_ENV_NAME}-${uniqueString}`
**Example:** `rg-dev-abc123xyz`

### AZURE_PRINCIPAL_ID
**Type:** String
**Set by:** azd (when using service principal)
**Description:** Service principal or managed identity ID
**Usage:** Assigning RBAC permissions

---

## Azure Service Variables

Common variables for Azure services:

### Storage Account

**AZURE_STORAGE_ACCOUNT_NAME**
- Storage account name (3-24 chars, lowercase, alphanumeric)
- Example: `stdevapp123`

**AZURE_STORAGE_CONNECTION_STRING**
- Full connection string for storage access
- Typically output from infrastructure

### Database

**DATABASE_NAME**
- Database name
- Example: `myapp-db`

**DATABASE_SERVER**
- Database server hostname
- Example: `myapp-sql.database.windows.net`

**DATABASE_CONNECTION_STRING**
- Full connection string
- Output from infrastructure
- **Security:** Use Key Vault references in production

### Redis Cache

**REDIS_HOST**
- Redis cache hostname

**REDIS_PORT**
- Redis port (usually 6380 for SSL)

**REDIS_KEY**
- Redis access key

### Application Insights

**APPLICATIONINSIGHTS_CONNECTION_STRING**
- Application Insights connection string
- Used for telemetry

**APPINSIGHTS_INSTRUMENTATIONKEY**
- Instrumentation key (legacy, use connection string)

---

## Infrastructure Outputs

Variables set by infrastructure templates after provisioning:

### Web App Endpoints

**API_ENDPOINT**
```bicep
output API_ENDPOINT string = 'https://${apiApp.properties.defaultHostName}'
```

**WEB_ENDPOINT**
```bicep
output WEB_ENDPOINT string = 'https://${webApp.properties.defaultHostName}'
```

### Resource Names

**API_APP_NAME**
```bicep
output API_APP_NAME string = apiApp.name
```

**WEB_APP_NAME**
```bicep
output WEB_APP_NAME string = webApp.name
```

### Connection Strings

**DATABASE_CONNECTION_STRING**
```bicep
output DATABASE_CONNECTION_STRING string = 'Server=${sqlServer.properties.fullyQualifiedDomainName};Database=${database.name}'
```

**STORAGE_CONNECTION_STRING**
```bicep
output STORAGE_CONNECTION_STRING string = 'DefaultEndpointsProtocol=https;AccountName=${storage.name};AccountKey=${storage.listKeys().keys[0].value}'
```

### Keys and Secrets

**COSMOS_KEY**
```bicep
output COSMOS_KEY string = cosmosAccount.listKeys().primaryMasterKey
```

**SERVICE_BUS_CONNECTION_STRING**
```bicep
output SERVICE_BUS_CONNECTION_STRING string = serviceBus.listKeys().primaryConnectionString
```

---

## Custom Application Variables

User-defined variables for application configuration:

### Application Settings

**LOG_LEVEL**
```bash
azd env set LOG_LEVEL debug    # dev
azd env set LOG_LEVEL error    # prod
```

**DEBUG_MODE**
```bash
azd env set DEBUG_MODE true    # dev
azd env set DEBUG_MODE false   # prod
```

### Feature Flags

**FEATURE_NEW_UI**
```bash
azd env set FEATURE_NEW_UI enabled
```

**ENABLE_ANALYTICS**
```bash
azd env set ENABLE_ANALYTICS true
```

### API Configuration

**API_BASE_URL**
```bash
azd env set API_BASE_URL https://api.example.com
```

**API_VERSION**
```bash
azd env set API_VERSION v2
```

### Third-Party Services

**SENDGRID_API_KEY**
```bash
azd env set SENDGRID_API_KEY <key>
```

**STRIPE_SECRET_KEY**
```bash
azd env set STRIPE_SECRET_KEY <key>
```

---

## CI/CD Variables

Variables for CI/CD pipeline integration:

### GitHub Actions

**AZURE_CLIENT_ID**
- Service principal client ID for OIDC

**AZURE_TENANT_ID**
- Azure tenant ID

**AZURE_CREDENTIALS**
- Service principal credentials (JSON)

### Azure DevOps

**servicePrincipalId**
- Service principal for deployment

**servicePrincipalKey**
- Service principal secret

---

## Variable Scoping

### Environment Level
Most variables are environment-specific:
```bash
azd env select dev
azd env set DATABASE_SKU Basic

azd env select prod
azd env set DATABASE_SKU Premium
```

### Global Level
Some settings apply globally:
```bash
azd config set defaults.location eastus2
azd config set defaults.subscription <id>
```

---

## Variable Usage Patterns

### In Infrastructure (Bicep)

**Reading environment variables:**
```bicep
param environmentName string = readEnvironmentVariable('AZURE_ENV_NAME')
param location string = readEnvironmentVariable('AZURE_LOCATION', 'eastus2')
param customValue string = readEnvironmentVariable('CUSTOM_VAR', 'default')
```

**Setting outputs:**
```bicep
output API_ENDPOINT string = 'https://${apiApp.properties.defaultHostName}'
output DATABASE_NAME string = database.name
```

### In Infrastructure (Terraform)

**Using variables:**
```terraform
variable "environment_name" {
  type    = string
  default = env("AZURE_ENV_NAME")
}

variable "location" {
  type    = string
  default = env("AZURE_LOCATION")
}
```

**Setting outputs:**
```terraform
output "API_ENDPOINT" {
  value = "https://${azurerm_app_service.api.default_hostname}"
}

output "DATABASE_NAME" {
  value = azurerm_sql_database.main.name
}
```

### In Application Code

**Node.js:**
```javascript
const endpoint = process.env.API_ENDPOINT;
const dbConnection = process.env.DATABASE_CONNECTION_STRING;
const logLevel = process.env.LOG_LEVEL || 'info';
```

**Python:**
```python
import os

endpoint = os.environ.get('API_ENDPOINT')
db_connection = os.environ['DATABASE_CONNECTION_STRING']
log_level = os.environ.get('LOG_LEVEL', 'info')
```

**.NET:**
```csharp
var endpoint = Environment.GetEnvironmentVariable("API_ENDPOINT");
var dbConnection = Environment.GetEnvironmentVariable("DATABASE_CONNECTION_STRING");
var logLevel = Environment.GetEnvironmentVariable("LOG_LEVEL") ?? "info";
```

---

## Best Practices

### Security

1. **Never commit `.env` files** - They contain secrets
2. **Use Key Vault for secrets** - Reference from infrastructure
3. **Rotate secrets regularly** - Especially for production
4. **Limit secret access** - Use managed identities when possible

### Organization

1. **Prefix custom variables** - Use consistent naming (e.g., `APP_*`)
2. **Document variables** - Maintain a README with required variables
3. **Set defaults in infrastructure** - Provide fallback values
4. **Group related variables** - Logically organize settings

### Environment Management

1. **Environment-specific values** - Don't share secrets across environments
2. **Test in lower environments** - Validate before production
3. **Automate variable setup** - Script common configurations
4. **Version control variable names** - Track required variables in code

---

## Common Variable Patterns

### Database Connection

**Development:**
```bash
azd env set DATABASE_CONNECTION_STRING "Server=localhost;Database=dev;..."
```

**Production:**
```bicep
// Reference Key Vault
output DATABASE_CONNECTION_STRING string = keyVault.getSecret('db-connection')
```

### Service Endpoints

**Internal services:**
```bash
# Set by infrastructure
API_ENDPOINT=https://app-api-prod.azurewebsites.net
WEB_ENDPOINT=https://app-web-prod.azurewebsites.net
```

**External services:**
```bash
azd env set EXTERNAL_API https://api.external.com
```

### Feature Flags

**Boolean flags:**
```bash
azd env set ENABLE_NEW_FEATURE true
azd env set DEBUG_MODE false
```

**In code:**
```javascript
const isEnabled = process.env.ENABLE_NEW_FEATURE === 'true';
```

### Multi-Value Configuration

**JSON configuration:**
```bash
azd env set CORS_ORIGINS '["https://app1.com","https://app2.com"]'
```

**In code:**
```javascript
const origins = JSON.parse(process.env.CORS_ORIGINS || '[]');
```

---

## Troubleshooting

### Variable not available in application

1. Check if set: `azd env get-values`
2. Verify infrastructure outputs
3. Redeploy: `azd deploy`
4. Check application reads environment correctly

### Variable not passed to infrastructure

1. Check parameter definition in Bicep/Terraform
2. Use `readEnvironmentVariable()` in Bicep
3. Verify parameter file references variable

### Variable overwritten after provision

1. Infrastructure outputs override set variables
2. Rename custom variable to avoid conflicts
3. Set after provision if needed

---

## Quick Reference

**View all variables:**
```bash
azd env get-values
```

**Set variable:**
```bash
azd env set KEY value
```

**Set for specific environment:**
```bash
azd env set KEY value --environment prod
```

**Remove variable:**
```bash
azd env set KEY ""
```

**Edit variables file directly:**
```bash
code .azure/<env-name>/.env
```
