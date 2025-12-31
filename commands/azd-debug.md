---
description: Diagnose and fix Azure Developer CLI deployment failures
argument-hint: [error message or "last"]
allowed-tools: [Task, Bash, Read, Grep, Glob]
model: sonnet
---

# azd-debug Command

Systematically diagnose azd deployment failures and provide actionable fixes.

## Usage

The user invoked this command with: `$ARGUMENTS`

## Processing

If the user provided specific error message as arguments, use that as context for debugging.

If the user provided "last" or no arguments, investigate the most recent deployment failure.

## Task

Launch the **deployment-debugger** agent to systematically diagnose the issue:

```
Use the Task tool with:
- subagent_type: "general-purpose"
- description: "Debug azd deployment failure"
- prompt: "Act as the deployment-debugger agent from the azd-maxxing plugin.

The user needs help debugging an azd deployment failure.

User's error context: $ARGUMENTS

Follow the deployment-debugger workflow:
1. Gather diagnostic information (azd version, auth status, environment info)
2. Identify the failure point (provisioning, deployment, hooks, auth)
3. Analyze common error patterns
4. Provide actionable fixes with specific commands

Output format:
## Diagnosis
[What went wrong]

## Root Cause
[Why it failed]

## Fix
1. [Specific step]
2. [Command to run]
3. [Verification]

## Prevention
[How to avoid in future]
"
```

## Additional Guidance

- If no azure.yaml exists, inform user this is not an azd project
- If user hasn't provided error details and you can't find recent logs, ask them to paste the error message
- For complex multi-service failures, take your time with thorough investigation
- Reference the azd-debugging skill for common error patterns
- Suggest bicep-maxxing or terraform-maxxing plugins for deep infrastructure issues
