# Azure Developer CLI Resources

Curated collection of Azure Developer CLI documentation, templates, tools, and learning resources.

## Table of Contents

- [Internal Documentation](#internal-documentation)
- [Documentation](#documentation)
- [Template Repositories](#template-repositories)
- [Tools & Installation](#tools--installation)
- [Learning Resources](#learning-resources)
- [GitHub Resources](#github-resources)
- [Reference](#reference)
- [Microsoft Resources](#microsoft-resources)

---

## Internal Documentation

Comprehensive guides created for the azd-maxxing plugin:

- **[Getting Started Guide](docs/getting-started.md)** - Complete beginner tutorial with first deployment walkthrough
- **[Template Repository](docs/template-repository.md)** - Detailed catalog of 30+ azd templates across all languages
- **[Language-Specific Guides](docs/language-guides.md)** - Comprehensive guides for Node.js, Python (uv), .NET, Java, Containers
- **[Troubleshooting Guide](docs/troubleshooting.md)** - Comprehensive troubleshooting for all error categories
- **[Comprehensive Guide](docs/comprehensive-guide.md)** - Complete technical reference for all azd features

[↑ Back to Top](#azure-developer-cli-resources)

---

## Documentation

### Getting Started

- [Azure Developer CLI Overview](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/overview)
- [Install Azure Developer CLI](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/install-azd)
- [Get Started Guide](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/get-started)
- [Supported Languages & Environments](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/supported-languages-environments)
- [Start with Existing Template](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/start-with-existing-template)
- [Start with App Code](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/start-with-app-code)
- [FAQ](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/faq)

### Templates & Configuration

- [azd Templates Overview](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/azd-templates)
- [Make Your Project azd-Compatible](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/make-azd-compatible)
- [azure.yaml Schema](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/azd-schema)
- [azure.yaml JSON Schema](https://aka.ms/azure.yaml.json)

### Infrastructure as Code

- [Use Terraform for azd](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/use-terraform-for-azd)
- [Terraform as IaC Provider Sample](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/azd-schema#terraform-as-iac-provider-sample)
- [Terraform Overview for Azure](https://learn.microsoft.com/en-us/azure/developer/terraform/overview)
- [Terraform vs Bicep Comparison](https://learn.microsoft.com/en-us/azure/developer/terraform/comparing-terraform-and-bicep?tabs=comparing-bicep-terraform-integration-features)
- [Terraform Quickstart](https://learn.microsoft.com/en-us/azure/developer/terraform/quickstart-configure)
- [Terraform State in Azure Storage](https://learn.microsoft.com/en-us/azure/developer/terraform/store-state-in-azure-storage)
- [Bicep Overview](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/overview?tabs=bicep)
- [Install Bicep](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/install)
- [Azure Resource Manager Template Deployment Modes](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deployment-modes)

### Environments & Variables

- [Work with Environments](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/work-with-environments)
- [Manage Environment Variables](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/manage-environment-variables)

### Debugging & Troubleshooting

- [Debug with VS Code](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/debug?pivots=ide-vs-code)
- [Debug with Visual Studio](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/debug?pivots=ide-vs)
- [Troubleshooting Guide](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/troubleshoot)
- [Common Azure Deployment Errors](https://learn.microsoft.com/en-us/azure/azure-resource-manager/troubleshooting/common-deployment-errors)
- [Cloud Shell Troubleshooting](https://learn.microsoft.com/en-us/azure/cloud-shell/troubleshooting#you-cant-run-the-docker-daemon)

### Extensibility

- [azd Extensibility](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/azd-extensibility)
- [Feature Versioning](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/feature-versioning)
- [Remote Environments Support](https://learn.microsoft.com/en-us/azure/developer/azure-developer-cli/remote-environments-support)

### Azure Services

- [Azure App Service](https://learn.microsoft.com/en-us/azure/app-service/)
- [Azure Cosmos DB Core API](https://learn.microsoft.com/en-us/learn/modules/intro-to-azure-cosmos-db-core-api/)
- [Azure Cosmos DB MongoDB API](https://learn.microsoft.com/en-us/azure/cosmos-db/mongodb/mongodb-introduction)
- [Azure SQL Database](https://learn.microsoft.com/en-us/azure/azure-sql/database/sql-database-paas-overview)
- [Azure Static Web Apps](https://learn.microsoft.com/en-us/azure/static-web-apps/)
- [Azure Functions](https://learn.microsoft.com/en-us/azure/azure-functions/)
- [Azure Container Apps](https://learn.microsoft.com/en-us/azure/container-apps/overview)
- [Azure Kubernetes Service (AKS)](https://learn.microsoft.com/en-us/azure/aks/)
- [Azure Monitor Live Stream](https://learn.microsoft.com/en-us/azure/azure-monitor/app/live-stream#get-started)

### Reference

- [azd CLI Reference](https://learn.microsoft.com/azure/developer/azure-developer-cli/reference)
- [Azure CLI Overview](https://learn.microsoft.com/en-us/cli/azure/what-is-azure-cli)
- [Install Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli)

---

[↑ Back to Top](#azure-developer-cli-resources)

## Template Repositories

### Node.js

- [todo-nodejs-mongo](https://github.com/azure-samples/todo-nodejs-mongo) - Node.js + MongoDB (App Service)
- [todo-nodejs-mongo-terraform](https://github.com/azure-samples/todo-nodejs-mongo-terraform) - Node.js + MongoDB (Terraform)
- [todo-nodejs-mongo-aca](https://github.com/azure-samples/todo-nodejs-mongo-aca) - Node.js + MongoDB (Container Apps)
- [todo-nodejs-mongo-swa-func](https://github.com/azure-samples/todo-nodejs-mongo-swa-func) - Node.js + SWA + Functions
- [todo-nodejs-mongo-aks](https://github.com/Azure-Samples/todo-nodejs-mongo-aks) - Node.js + MongoDB (AKS)

### Python

- [todo-python-mongo](https://github.com/azure-samples/todo-python-mongo) - Python + MongoDB (App Service)
- [todo-python-mongo-terraform](https://github.com/azure-samples/todo-python-mongo-terraform) - Python + MongoDB (Terraform)
- [todo-python-mongo-aca](https://github.com/azure-samples/todo-python-mongo-aca) - Python + MongoDB (Container Apps)
- [todo-python-mongo-swa-func](https://github.com/Azure-Samples/todo-python-mongo-swa-func) - Python + SWA + Functions
- [msdocs-python-flask-webapp-quickstart](https://github.com/Azure-Samples/msdocs-python-flask-webapp-quickstart) - Flask Web App

### .NET / C#

- [todo-csharp-cosmos-sql](https://github.com/Azure-Samples/todo-csharp-cosmos-sql) - ASP.NET Core + Cosmos DB SQL API
- [todo-csharp-sql](https://github.com/azure-samples/todo-csharp-sql) - ASP.NET Core + SQL Database
- [todo-csharp-sql-swa-func](https://github.com/Azure-Samples/todo-csharp-sql-swa-func) - ASP.NET + SWA + Functions

### Java

- [todo-java-mongo-aca](https://github.com/azure-samples/todo-java-mongo-aca) - Java + MongoDB (Container Apps)
- [todo-java-mongo](https://github.com/Azure-Samples/todo-java-mongo) - Java + MongoDB (App Service)

### Starter Templates

- [hello-azd](https://github.com/Azure-Samples/hello-azd) - Minimal Hello World template
- [azd-starter-bicep](https://github.com/Azure-Samples/azd-starter-bicep) - Bicep starter template
- [azd-starter-terraform](https://github.com/Azure-Samples/azd-starter-terraform) - Terraform starter template

---

[↑ Back to Top](#azure-developer-cli-resources)

## Tools & Installation

### Installation Scripts

- [Linux/macOS Install Script](https://aka.ms/install-azd.sh)
- [Windows Install Script (PowerShell)](https://aka.ms/install-azd.ps1)
- [Uninstall Script](https://aka.ms/uninstall-azd.sh)
- [Advanced Installation Scenarios](https://github.com/Azure/azure-dev/blob/main/cli/installer/README.md#advanced-installation-scenarios)

### VS Code Extensions

- [Azure Developer CLI Extension](https://marketplace.visualstudio.com/items?itemName=ms-azuretools.azure-dev)
- [Remote Containers Extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)

### Dev Containers

- [VS Code Remote Containers](https://code.visualstudio.com/docs/remote/containers)
- [Create Dev Container](https://code.visualstudio.com/docs/devcontainers/create-dev-container)
- [Dev Containers Overview](https://code.visualstudio.com/docs/devcontainers/containers)
- [Dev Container Features](https://containers.dev/features)
- [containers.dev](https://containers.dev)
- [Codespaces Known Limitations](https://code.visualstudio.com/docs/remote/codespaces#_known-limitations-and-adaptations)
- [azd-starter-bicep devcontainer.json](https://github.com/Azure-Samples/azd-starter-bicep/blob/main/.devcontainer/devcontainer.json)

### Other Tools

- [Docker Installation](https://aka.ms/azure-dev/docker-install)
- [Docker Get Started](https://docs.docker.com/get-docker/)
- [GitHub CLI](https://cli.github.com/)
- [Node.js](https://nodejs.org/)
- [Python Downloads](https://www.python.org/downloads/)
- [.NET 6.0 Download](https://dotnet.microsoft.com/download/dotnet/6.0)
- [OpenJDK 17](https://learn.microsoft.com/en-us/java/openjdk/download#openjdk-17)
- [Buildpacks.io](https://buildpacks.io/)

---

[↑ Back to Top](#azure-developer-cli-resources)

## Learning Resources

### Training Modules

- [Introduction to Azure Developer CLI](https://learn.microsoft.com/en-us/training/modules/introduction-to-azure-developer-cli)
- [Build Your First azd Template](https://learn.microsoft.com/en-us/training/modules/build-first-azd-template/)
- [Azure Developer CLI Learning Path](https://learn.microsoft.com/training/paths/azure-developer-cli)

### Videos

- [Azure Developer CLI Introduction](https://www.youtube.com/watch?v=VTk-FhJyo7s)
- [azd Overview Video](https://www.youtube.com/watch?v=9z3PiHSCcYs)
- [azd Playlist](https://www.youtube.com/watch?v=_MNndbEPvYQ&list=PLq8oMtzrBmrhdtmthuGO9pOHRUqD-BmWh&index=1)
- [azd Deep Dive](https://www.youtube.com/watch?v=uhFXxHnhJts)
- [Microsoft Developer YouTube](https://www.youtube.com/@MicrosoftDeveloper)

### Community

- [Awesome azd](https://azure.github.io/awesome-azd/) - Community template gallery
- [Awesome azd GitHub](https://github.com/Azure/awesome-azd)
- [Contribute to Awesome azd](https://azure.github.io/awesome-azd/docs/contribute)
- [azd Templates Topic on GitHub](https://github.com/topics/azd-templates)
- [Microsoft Learn Blog](https://techcommunity.microsoft.com/t5/microsoft-learn-blog/bg-p/MicrosoftLearnBlog)

---

[↑ Back to Top](#azure-developer-cli-resources)

## GitHub Resources

### Core Repositories

- [Azure/azure-dev](https://github.com/Azure/azure-dev) - Main azd CLI repository
- [Azure-Samples GitHub](https://github.com/Azure-Samples) - Official sample templates
- [azd Releases](https://github.com/Azure/azure-dev/releases)

### Contributing

- [Contributing Guide](https://github.com/Azure/azure-dev/blob/main/cli/azd/CONTRIBUTING.md)
- [azd Wiki](https://github.com/Azure/azure-dev/wiki)
- [Feature Stages](https://github.com/Azure/azure-dev/blob/main/cli/azd/docs/feature-stages.md)
- [Alpha Features](https://github.com/Azure/azure-dev/blob/main/cli/azd/docs/alpha-features.md)

### Issues & Discussions

- [GitHub Discussions](https://github.com/Azure/azure-dev/discussions)
- [Create GitHub Issue](https://github.com/Azure/azure-dev/issues/new/choose)
- [Browse Issues](https://github.com/Azure/azure-dev/issues)

---

[↑ Back to Top](#azure-developer-cli-resources)

## Reference

### Azure Architecture & Integration

- [Azure Architecture Browse](https://learn.microsoft.com/azure/architecture/browse/)
- [Azure Portal](https://portal.azure.com)
- [Azure Free Account](https://azure.microsoft.com/pricing/purchase-options/azure-account?cid=msft_learn)
- [Connect from Azure with Secret](https://learn.microsoft.com/en-us/azure/developer/github/connect-from-azure-secret)
- [GitHub OIDC Security Hardening](https://docs.github.com/actions/deployment/security-hardening-your-deployments/about-security-hardening-with-openid-connect)
- [GitHub Codespaces](https://github.com/features/codespaces)

### Terraform Registry

- [Azure Provider for Terraform](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/guides/azure_cli)
- [Terraform State Documentation](https://www.terraform.io/language/state)

### Azure Cloud Shell

- [Cloud Shell Usage Limits](https://learn.microsoft.com/en-us/azure/cloud-shell/limitations#usage-limits)

### Other

- [Visual Studio Preview](https://visualstudio.microsoft.com/vs/preview/)
- [azd May 2023 Release Notes](https://aka.ms/azd-may-2023)
- [azd Overview (short link)](https://aka.ms/azd)

---

[↑ Back to Top](#azure-developer-cli-resources)

## Microsoft Resources

### Documentation & Contribution

- [Azure Dev Docs (GitHub)](https://github.com/MicrosoftDocs/azure-dev-docs)
- [Microsoft Learn](https://learn.microsoft.com)
- [Contribute to Microsoft Docs](https://learn.microsoft.com/en-us/contribute)
- [Microsoft Answers Q&A](https://learn.microsoft.com/answers/questions/)

### Legal & Privacy

- [Microsoft Privacy Statement](https://privacy.microsoft.com/privacystatement)
- [Terms of Use](https://learn.microsoft.com/en-us/legal/termsofuse)
- [Trademarks](https://www.microsoft.com/legal/intellectualproperty/Trademarks/)
- [Principles for AI Generated Content](https://learn.microsoft.com/en-us/principles-for-ai-generated-content)
