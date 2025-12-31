---
description: Comprehensive Azure Developer CLI assistant
argument-hint: [command or question]
allowed-tools: [Task, Bash, Read, AskUserQuestion]
model: sonnet
---

# azd Command

Main entry point for Azure Developer CLI assistance. Routes to specialized commands or provides general guidance.

## Usage

The user invoked this command with: `$ARGUMENTS`

## Routing Logic

### If Arguments Look Like a Specific Command

**Debugging patterns:**
- Contains: "debug", "error", "failed", "broken", "not working"
- Route to: `/azd-debug` command

**Template patterns:**
- Contains: "template", "create template", "validate template"
- Route to: `/azd-template` command

**Initialization patterns:**
- Contains: "init", "initialize", "start", "new project"
- Route to: `/azd-init` command

**Environment patterns:**
- Contains: "env", "environment", "variables"
- Provide quick help or launch azd-guide

### If Arguments Are a Question

Launch the azd-guide agent for adaptive assistance:

```
Use the Task tool with:
- subagent_type: "general-purpose"
- description: "Answer azd question"
- prompt: "Act as the azd-guide agent from the azd-maxxing plugin.

The user has a question about Azure Developer CLI: $ARGUMENTS

Provide adaptive guidance based on their apparent experience level.
Use relevant skills (azd-fundamentals, azd-debugging, azd-templates, azd-environments) as needed.
Give practical, actionable answers with specific commands when appropriate.
"
```

### If No Arguments

Provide an interactive menu:

```
I can help you with Azure Developer CLI (azd).

Use the AskUserQuestion tool:

Question: "What would you like help with?"
Options:
1. "Debugging deployment failures"
   Description: "Diagnose and fix deployment or provisioning errors"
   → Route to /azd-debug

2. "Working with templates"
   Description: "Create, validate, or analyze azd templates"
   → Route to /azd-template

3. "Initializing a project"
   Description: "Set up a new azd project from scratch or template"
   → Route to /azd-init

4. "General azd questions"
   Description: "Learn about azd concepts, commands, or best practices"
   → Launch azd-guide agent
```

## Quick Help Topics

If the user's question is simple, provide quick answers without launching agents:

### "How do I deploy?"
```
To deploy your azd project:

azd up

This will:
1. Provision infrastructure (if needed)
2. Build your application
3. Deploy to Azure
4. Show you the service endpoints

First time? Make sure you're authenticated:
azd auth login

Need more help? Use /azd-init to set up a project.
```

### "How do I set environment variables?"
```
To set environment variables:

azd env set KEY value

Examples:
azd env set DATABASE_NAME mydb
azd env set API_KEY secret123

View all variables:
azd env get-values

For more on environments, ask: /azd about environments
```

### "How do I switch environments?"
```
To switch between environments:

azd env select <env-name>

Examples:
azd env select dev
azd env select prod

List environments:
azd env list

Create new environment:
azd env new <name>
```

### "What's the difference between up, provision, and deploy?"
```
azd up         → Provision infrastructure + deploy app (all-in-one)
azd provision  → Only provision/update infrastructure
azd deploy     → Only deploy application code

Typical workflow:
- First time: azd up (does everything)
- Code changes: azd deploy (faster, skips infrastructure)
- Infra changes: azd provision (updates resources only)
```

## Routing Examples

**Input:** `/azd my deployment failed`
→ Route to `/azd-debug my deployment failed`

**Input:** `/azd create a template for my app`
→ Route to `/azd-template create`

**Input:** `/azd how do I get started?`
→ Route to `/azd-init`

**Input:** `/azd what is azure.yaml?`
→ Launch azd-guide agent with question

**Input:** `/azd` (no arguments)
→ Show interactive menu

## Integration Points

**Specialized Commands:**
- `/azd-debug` - Deployment troubleshooting
- `/azd-template` - Template operations
- `/azd-init` - Project initialization

**Agents:**
- **deployment-debugger** - Systematic failure diagnosis
- **template-architect** - Template design and validation
- **azd-guide** - Adaptive Q&A assistant

**Skills:**
- **azd-debugging** - Troubleshooting knowledge
- **azd-templates** - Template guidance
- **azd-fundamentals** - Core concepts
- **azd-environments** - Environment management

## Context Awareness

**If in azd project (azure.yaml exists):**
- Assume user wants help with current project
- Offer project-specific assistance
- Can run diagnostic commands

**If not in azd project:**
- Focus on initialization
- Suggest templates
- Guide through setup process

**Check:**
```bash
if [ -f "azure.yaml" ]; then
  echo "azd project detected"
  # Offer project-specific help
else
  echo "Not an azd project"
  # Suggest initialization
fi
```

## Helpful Context to Provide

When launching agents or providing help:

**Always mention:**
- Specialized commands available (`/azd-debug`, `/azd-template`, `/azd-init`)
- Related skills that apply to the topic
- Official documentation link if relevant

**Adapt to user level:**
- Beginners: More explanation, step-by-step
- Experienced: Direct answers, options
- Detect from question complexity and terminology

## Error Handling

**azd not installed:**
```
azd is not installed.

Install it:
- Linux/macOS: curl -fsSL https://aka.ms/install-azd.sh | bash
- Windows: powershell -ex AllSigned -c "Invoke-RestMethod 'https://aka.ms/install-azd.ps1' | Invoke-Expression"

After installing, authenticate:
azd auth login
```

**Not authenticated:**
```
You're not logged into Azure.

Login:
azd auth login

This will open a browser for authentication.
```

**Unknown command/topic:**
```
I'm not sure about "$ARGUMENTS".

Available help:
- /azd-debug - For deployment failures
- /azd-template - For template work
- /azd-init - For project setup
- /azd [question] - Ask any azd question

Or ask me more specifically, like:
- "How do I deploy to Azure?"
- "What is azure.yaml?"
- "How do I debug a failed deployment?"
```

## Output Tone

- **Friendly and helpful** - Never condescending
- **Practical** - Focus on actionable steps
- **Concise** - Respect the user's time
- **Adaptive** - Match the user's expertise level
- **Clear** - Use examples and specific commands
