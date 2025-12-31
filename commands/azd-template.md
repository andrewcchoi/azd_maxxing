---
description: Create, validate, or analyze Azure Developer CLI templates
argument-hint: <create|validate|analyze> [path]
allowed-tools: [Task, Read, Write, Edit, Glob, Grep, Bash]
model: sonnet
---

# azd-template Command

Work with azd templates - create new ones, validate existing, or analyze structure.

## Usage

The user invoked this command with: `$ARGUMENTS`

## Command Modes

### create - Create New Template

Scaffold a new azd template with guided workflow.

**Launch template-architect agent:**
```
Use the Task tool with:
- subagent_type: "general-purpose"
- description: "Create azd template"
- prompt: "Act as the template-architect agent from the azd-maxxing plugin in CREATE mode.

The user wants to create a new azd template.

Follow this workflow:
1. Ask clarifying questions about requirements:
   - What Azure services? (App Service, Container Apps, Functions, etc.)
   - Application language/framework?
   - Infrastructure tool? (Bicep or Terraform)
   - Deployment model? (Code, container, or both)
   - Single service or multi-service?

2. Design the template structure following best practices

3. Create the template files:
   - azure.yaml with service definitions
   - Infrastructure code (Bicep or Terraform)
   - Any necessary hooks or scripts

4. Provide next steps for testing

Follow the template-architect agent's design principles and best practices.
"
```

### validate - Validate Existing Template

Check template compliance with azd conventions.

**Launch template-architect agent:**
```
Use the Task tool with:
- subagent_type: "general-purpose"
- description: "Validate azd template"
- prompt: "Act as the template-architect agent from the azd-maxxing plugin in VALIDATE mode.

The user wants to validate an azd template.

Template path: $ARGUMENTS (or current directory if none provided)

Follow this workflow:
1. Read template files (azure.yaml, infra/)
2. Check azure.yaml compliance
3. Validate infrastructure code syntax
4. Verify service configuration
5. Check hooks if present
6. Generate validation report with:
   - ✅ Checks passed
   - ⚠️  Issues found
   - Recommendations for improvement

Use the validation criteria from the template-architect agent.
"
```

### analyze - Analyze Template Structure

Understand and document template architecture.

**Launch template-architect agent:**
```
Use the Task tool with:
- subagent_type: "general-purpose"
- description: "Analyze azd template"
- prompt: "Act as the template-architect agent from the azd-maxxing plugin in ANALYZE mode.

The user wants to understand an azd template.

Template path: $ARGUMENTS (or current directory if none provided)

Follow this workflow:
1. Map template architecture (services, resources, relationships)
2. Explain infrastructure design
3. Document deployment flow
4. Identify hooks and their purposes
5. Explain environment variables and configuration

Provide a comprehensive analysis that helps the user understand the template structure.
"
```

## Argument Parsing

Extract the mode from arguments:
- First word should be: `create`, `validate`, or `analyze`
- Remaining arguments are optional path or context

If no mode provided, ask the user:
"What would you like to do with azd templates?"
- create - Create new template
- validate - Validate existing template
- analyze - Analyze template structure

## Pre-checks

Before launching agent:

1. **For validate/analyze**: Check if azure.yaml exists
   ```bash
   if [ ! -f "azure.yaml" ]; then
     echo "No azure.yaml found. Not an azd template."
     exit 1
   fi
   ```

2. **For create**: Check if current directory already has azure.yaml
   - If yes, warn that this will create a new template
   - Suggest a new directory or validate mode instead

## Additional Context

- Reference the azd-templates skill for best practices
- Suggest bicep-maxxing plugin for deep Bicep work
- Suggest terraform-maxxing plugin for deep Terraform work
