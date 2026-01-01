# azd-maxxing

Comprehensive Claude Code plugin for Azure Developer CLI (azd) assistance.

## Overview

**azd-maxxing** provides adaptive, intelligent assistance for working with Azure Developer CLI, covering debugging, template creation, project initialization, environment management, and deployment workflows.

## Features

### Commands

| Command | Description |
|---------|-------------|
| `/azd` | Main entry point - routes to specialized help or provides guidance |
| `/azd-debug` | Diagnose and fix deployment failures |
| `/azd-template` | Create, validate, or analyze azd templates |
| `/azd-init` | Initialize new azd project with guided setup |

### Agents

| Agent | Purpose |
|-------|---------|
| **deployment-debugger** | Systematically diagnose azd deployment failures |
| **template-architect** | Design and validate azd-compatible templates |
| **azd-guide** | Adaptive assistant adjusting to user expertise level |

### Skills

| Skill | When It Activates |
|-------|-------------------|
| **azd-debugging** | Deployment failures, errors, troubleshooting |
| **azd-templates** | Template creation, azure.yaml configuration |
| **azd-fundamentals** | Basic concepts, getting started, core workflows |
| **azd-environments** | Environment management, variables, multi-env setup |

### Hooks

- **SessionStart** - Automatically detects azd projects and provides context

## Documentation

Comprehensive guides for working with Azure Developer CLI:

**[Getting Started Guide](docs/getting-started.md)**
- Complete beginner tutorial
- Step-by-step first deployment walkthrough
- Installation for all platforms (Windows, macOS, Linux)
- Understanding project structure (azure.yaml, infra/, .azure/)
- Common workflows (deploy, provision, environments)
- Troubleshooting section

**[Template Repository](docs/template-repository.md)**
- Detailed catalog of 30+ azd templates across all languages
- Node.js, Python (Django/FastAPI/Flask), .NET, Java templates
- Template selection guide by language, database, and hosting platform
- Quick start commands and customization tips for each template
- Architecture diagrams and Azure services for each

**[Language-Specific Guides](docs/language-guides.md)**
- Comprehensive guides for Node.js, Python, .NET, Java, and Containers
- Python guide focuses on uv for fast package management
- Installation, deployment, and workflows for each language
- Framework selection (Django vs FastAPI vs Flask for Python)
- Troubleshooting language-specific issues

**[Troubleshooting Guide](docs/troubleshooting.md)**
- Comprehensive troubleshooting for all error categories
- Installation, authentication, provisioning, and deployment issues
- Debug mode and diagnostic commands
- Solutions with source links to official documentation
- GitHub Discussions and Issues guidance

**[Comprehensive Guide](docs/comprehensive-guide.md)**
- Complete technical reference for all azd features
- Full azure.yaml schema with all configuration options
- Every azd command documented with examples
- Infrastructure as Code (Bicep and Terraform integration)
- All deployment targets (App Service, Container Apps, Functions, AKS, Static Web Apps)
- Advanced topics (CI/CD, multi-environment workflows, hooks, extensibility)

**[Resource Links](azd-links.md)**
- Curated collection of 200+ official documentation links
- Organized by category: documentation, templates, tools, learning resources
- Template repositories for all major languages
- Community resources and contribution guides

## Installation

### Local Development

1. Clone or place this repository in your workspace:
```bash
cd /workspace/maxx_azd
```

2. The plugin is ready to use from this directory.

### Install as Claude Code Plugin

```bash
# Link to local plugins directory
ln -s /workspace/maxx_azd ~/.claude/plugins/local/azd-maxxing

# Or copy to plugins directory
cp -r /workspace/maxx_azd ~/.claude/plugins/local/azd-maxxing
```

Restart Claude Code to load the plugin.

## Usage

### Quick Start

**General help:**
```
/azd
```

**Debug deployment failure:**
```
/azd-debug last
/azd-debug ResourceNotFound error
```

**Create new template:**
```
/azd-template create
```

**Initialize project:**
```
/azd-init
/azd-init todo-nodejs-mongo
```

### Example Workflows

#### Debugging a Failed Deployment

```
User: /azd-debug my provision failed

Plugin:
1. Launches deployment-debugger agent
2. Gathers diagnostic info (azd show, logs, config)
3. Identifies failure point (provisioning)
4. Analyzes error patterns
5. Provides specific fix steps
```

#### Creating Custom Template

```
User: /azd-template create

Plugin:
1. Launches template-architect agent
2. Asks about requirements (services, language, infra)
3. Designs template structure
4. Creates azure.yaml and infrastructure code
5. Provides testing instructions
```

#### Getting Started

```
User: /azd-init

Plugin:
1. Checks if azd installed
2. Verifies authentication
3. Presents template options
4. Guides through initialization
5. Explains next steps (azd up)
```

## Plugin Structure

```
azd-maxxing/
├── .claude-plugin/
│   └── plugin.json           # Plugin manifest
├── commands/                  # Slash commands
│   ├── azd.md               # Main router
│   ├── azd-debug.md         # Debug command
│   ├── azd-template.md      # Template command
│   └── azd-init.md          # Init command
├── agents/                    # Autonomous agents
│   ├── deployment-debugger.md
│   ├── template-architect.md
│   └── azd-guide.md
├── skills/                    # Context-loaded knowledge
│   ├── azd-debugging/
│   ├── azd-templates/
│   ├── azd-fundamentals/
│   └── azd-environments/
├── hooks/                     # Lifecycle hooks
│   ├── hooks.json
│   └── detect-azd-project.sh
└── README.md                  # This file
```

## Adaptive Assistance

The plugin adapts to user expertise:

**Beginners:**
- Step-by-step instructions
- Concept explanations
- Detailed context

**Intermediate:**
- Direct solutions
- Multiple approaches
- Trade-offs explained

**Advanced:**
- Technical details
- Optimization patterns
- Architecture discussions

## Integration with Other Plugins

**Companion plugins** (future):
- **bicep-maxxing** - Deep Bicep authoring and validation
- **terraform-maxxing** - Terraform for Azure assistance

azd-maxxing provides basic Bicep/Terraform awareness for debugging but defers to specialized plugins for deep infrastructure work.

## Skills Deep Dive

### azd-debugging

**Triggers:**
- "deployment failed"
- "azd error"
- "provision failed"
- Error codes or messages

**Provides:**
- Systematic troubleshooting workflow
- Common error catalog
- Diagnostic commands
- Fix strategies

### azd-templates

**Triggers:**
- "create template"
- "azure.yaml"
- "azd template"
- "infra folder"

**Provides:**
- Template structure guidance
- azure.yaml schema reference
- Infrastructure patterns
- Best practices

### azd-fundamentals

**Triggers:**
- "new to azd"
- "azd basics"
- "how does azd work"
- "getting started"

**Provides:**
- Core concepts
- Essential commands
- Workflow explanation
- Learning resources

### azd-environments

**Triggers:**
- "azd env"
- "environment variables"
- "multiple environments"
- "dev vs prod"

**Provides:**
- Environment management
- Variable configuration
- Multi-env workflows
- Security best practices

## Development

### Requirements

- Claude Code CLI
- Azure Developer CLI (for testing)
- Azure subscription (for testing deployments)

### Testing the Plugin

```bash
# Navigate to plugin directory
cd /workspace/maxx_azd

# Test commands
/azd
/azd-debug
/azd-template
/azd-init

# Test in an azd project
cd /path/to/azd-project
/azd-debug last
```

### Extending the Plugin

**Add a new command:**
1. Create `commands/new-command.md` with frontmatter
2. Follow existing command patterns
3. Test with `/new-command`

**Add a new skill:**
1. Create `skills/new-skill/SKILL.md`
2. Define clear trigger conditions in description
3. Add reference materials in `references/`

**Add a new agent:**
1. Create `agents/new-agent.md`
2. Define tools, model, and color
3. Write clear system prompt
4. Reference from commands or skills

## Troubleshooting

### Plugin not loading

```bash
# Check plugin structure
ls -la .claude-plugin/plugin.json

# Verify JSON syntax
cat .claude-plugin/plugin.json | jq
```

### Commands not found

```bash
# Check commands directory
ls commands/

# Verify markdown frontmatter
head -20 commands/azd.md
```

### Skills not activating

- Check skill description field for trigger keywords
- Ensure SKILL.md has proper frontmatter
- Skills load based on conversation context

### Hooks not running

```bash
# Make scripts executable
chmod +x hooks/detect-azd-project.sh

# Test hook script
bash hooks/detect-azd-project.sh
```

## Contributing

This plugin is part of the azd-maxxing ecosystem. Future plans include:

1. **bicep-maxxing** - Bicep authoring and validation
2. **terraform-maxxing** - Terraform for Azure
3. **Shared marketplace** - Centralized plugin distribution

## Resources

- **Azure Developer CLI:** https://learn.microsoft.com/azure/developer/azure-developer-cli/
- **Template Gallery:** https://github.com/Azure-Samples
- **azd GitHub:** https://github.com/Azure/azure-dev
- **Claude Code:** https://github.com/anthropics/claude-code

## License

MIT

## Author

Created as part of the vibe-code-maxxing initiative.

---

**Built with Claude Code**

For issues or suggestions, open an issue in the repository.
