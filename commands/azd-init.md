---
description: Initialize new Azure Developer CLI project with guided setup
argument-hint: [template-name]
allowed-tools: [Bash, Read, AskUserQuestion, Task]
model: sonnet
---

# azd-init Command

Guide users through initializing a new azd project, either from a template or by configuring an existing project.

## Usage

The user invoked this command with: `$ARGUMENTS`

## Processing

### If template name provided
Launch the azd-guide agent to help with template-based initialization:

```
Use the Task tool with:
- subagent_type: "general-purpose"
- description: "Initialize azd project from template"
- prompt: "Act as the azd-guide agent from the azd-maxxing plugin.

The user wants to initialize a new azd project from template: $ARGUMENTS

Guide them through:
1. Verify azd is installed: azd version
2. Authenticate if needed: azd auth login --check-status
3. Initialize from template: azd init --template $ARGUMENTS
4. Explain what was created (azure.yaml, infra/, src/)
5. Suggest next steps: azd up to deploy

Adjust explanation depth based on user's apparent experience level.
Use the azd-fundamentals skill for concept explanations if needed.
"
```

### If no template provided
Offer interactive setup with template selection:

```
I can help you initialize a new azd project.

Use the AskUserQuestion tool to ask:

Question: "How would you like to start?"
Options:
1. "Use a template" (Recommended) - Start from pre-built sample
   Description: "Fastest way to get started. Choose from Node.js, Python, .NET templates with common architectures."

2. "Configure existing project" - Add azd to your existing application
   Description: "You have existing code and want to add azd support (azure.yaml and infrastructure)."

3. "Browse templates first" - See what's available
   Description: "List available templates to understand options before choosing."
```

Based on their answer:

**Option 1: Use a template**
Ask follow-up question about language/framework:

```
Question: "What's your application stack?"
Options:
1. "Node.js/JavaScript" - Node.js templates
2. "Python" - Python templates
3. ".NET/C#" - .NET templates
4. "Java" - Java templates
5. "Show all templates" - Complete list
```

Then show relevant templates and guide through `azd init --template <name>`.

**Option 2: Configure existing project**
Launch azd-guide agent for custom setup:

```
This requires creating azure.yaml and infrastructure code.

Use the Task tool with azd-guide agent to:
1. Understand their application structure
2. Identify Azure services needed
3. Guide through creating azure.yaml
4. Help set up infrastructure (Bicep or Terraform)

For complex setup, suggest using /azd-template create instead.
```

**Option 3: Browse templates**
List templates:

```bash
azd template list
```

Then loop back to Option 1 with template selection.

## Pre-checks

Before proceeding:

1. **Check if azd is installed:**
```bash
azd version
```
If not found, provide installation instructions.

2. **Check if already in azd project:**
```bash
if [ -f "azure.yaml" ]; then
  echo "This directory already has azure.yaml. Already initialized?"
fi
```

3. **Check authentication:**
```bash
azd auth login --check-status
```
If not authenticated, prompt to login first.

## Common Templates to Suggest

### Node.js
- `todo-nodejs-mongo` - Node.js + Express + MongoDB
- `todo-nodejs-postgres` - Node.js + PostgreSQL

### Python
- `todo-python-mongo` - Python + FastAPI + MongoDB
- `todo-python-postgres` - Python + PostgreSQL

### .NET
- `todo-csharp-sql` - ASP.NET Core + SQL Database
- `todo-csharp-cosmos` - ASP.NET Core + Cosmos DB

### Full Stack
- `todo-nodejs-mongo` - React + Node.js + MongoDB
- `todo-python-mongo` - React + Python + MongoDB

## Post-Initialization Guidance

After successful initialization, guide the user:

```
✅ Project initialized!

What was created:
- azure.yaml - Your azd configuration
- infra/ - Infrastructure code (Bicep/Terraform)
- src/ - Application code (if from template)
- .azure/ - Will contain environment state

Next steps:
1. Review azure.yaml to understand services
2. Deploy to Azure: azd up
3. This will:
   - Create Azure resources
   - Deploy your application
   - Show you the endpoint URLs

Need help? Use /azd command for guidance.
```

## Helpful Context

**For beginners:**
- Explain that templates are learning tools
- Emphasize that they can customize after initialization
- Mention that `azd up` is the next command

**For experienced users:**
- Mention they can inspect infra/ to see infrastructure
- Note they can modify azure.yaml before deploying
- Suggest `azd provision --preview` to see what will be created

## Integration with Other Components

- Use **azd-guide** agent for adaptive guidance
- Reference **azd-fundamentals** skill for concept explanations
- Suggest **/azd-template create** for custom template needs
- Point to **azd-templates** skill for azure.yaml details

## Error Handling

**azd not installed:**
```
azd is not installed. Install it first:

Linux/macOS:
curl -fsSL https://aka.ms/install-azd.sh | bash

Windows (PowerShell):
powershell -ex AllSigned -c "Invoke-RestMethod 'https://aka.ms/install-azd.ps1' | Invoke-Expression"
```

**Not authenticated:**
```
Please login to Azure first:
azd auth login
```

**Template not found:**
```
Template '<name>' not found.

Browse available templates:
azd template list

Or visit: https://github.com/Azure-Samples
```

**Directory not empty:**
```
This directory contains files. azd init works best in an empty directory.

Options:
1. Create a new directory: mkdir my-project && cd my-project
2. Continue anyway (files will be merged)
3. Use /azd-template create to configure this project
```
