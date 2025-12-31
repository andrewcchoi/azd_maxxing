#!/bin/bash

# Detect Azure Developer CLI (azd) project and provide context

# Check if azure.yaml exists
if [ ! -f "azure.yaml" ]; then
  exit 0  # Not an azd project, exit silently
fi

# Initialize context
CONTEXT="azd project detected"
SERVICES=""
ENVIRONMENT=""
INFRA_TYPE=""

# Extract services from azure.yaml
if command -v yq &> /dev/null; then
  SERVICES=$(yq eval '.services | keys | join(", ")' azure.yaml 2>/dev/null)
elif command -v python3 &> /dev/null; then
  SERVICES=$(python3 -c "
import yaml
try:
    with open('azure.yaml', 'r') as f:
        data = yaml.safe_load(f)
        services = data.get('services', {})
        print(', '.join(services.keys()) if services else '')
except: pass
" 2>/dev/null)
fi

# Detect current environment
if [ -d ".azure" ]; then
  # Try to read default environment
  if [ -f ".azure/config.json" ]; then
    ENVIRONMENT=$(grep -oP '"defaultEnvironment"\s*:\s*"\K[^"]+' .azure/config.json 2>/dev/null)
  fi

  # If no default found, list available environments
  if [ -z "$ENVIRONMENT" ] && [ -d ".azure" ]; then
    ENV_DIRS=$(ls -d .azure/*/ 2>/dev/null | xargs -n1 basename 2>/dev/null | tr '\n' ',' | sed 's/,$//')
    if [ -n "$ENV_DIRS" ]; then
      ENVIRONMENT="available: $ENV_DIRS"
    fi
  fi
fi

# Detect infrastructure type
if [ -d "infra" ]; then
  if ls infra/*.bicep &> /dev/null; then
    INFRA_TYPE="bicep"
  elif ls infra/*.tf &> /dev/null; then
    INFRA_TYPE="terraform"
  elif [ -d "infra/terraform" ]; then
    INFRA_TYPE="terraform"
  fi
fi

# Build context message
MSG="$CONTEXT"
[ -n "$SERVICES" ] && MSG="$MSG | services: [$SERVICES]"
[ -n "$ENVIRONMENT" ] && MSG="$MSG | env: $ENVIRONMENT"
[ -n "$INFRA_TYPE" ] && MSG="$MSG | infra: $INFRA_TYPE"

# Output JSON for Claude
cat <<EOF
{
  "hookSpecificOutput": {
    "hookEventName": "SessionStart",
    "additionalContext": "$MSG"
  }
}
EOF
