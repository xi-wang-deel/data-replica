# Looker Suite 


A suite of tools and scripts for interacting with Looker via its reverse-engineered API, enabling streamlined workflows directly from the command line.

## Overview

This repository provides a CLI utility to:

- **Checkout Looker Branch**: Switch to a specific branch in Looker's development mode
- **Validate LookML Code**: Run Looker's content validator (equivalent to the "Validate LookML" feature in Looker's UI)

## Prerequisites
Update your `venv` with the latest dependencies. For detailed instructions, refer to the main [README](https://github.com/letsdeel/data?tab=readme-ov-file#data-repository) of the repository.

## Commands

### 1. Checkout Branch

Switches Looker to the specified branch in development mode.

```bash
looker_test_suite checkout
```

### 2. Validate LookML (Content Validator)

**Automatically checks out the specified branch and runs Looker's content validator** - equivalent to clicking `Validate LookML` in Looker's UI. You don't need to manually checkout the branch first.

```bash
looker_test_suite lint
```

## Common Parameters

All commands support the following parameters:


| Parameter                | Description                                                       | Default            |
| ------------------------ | ----------------------------------------------------------------- | ------------------ |
| `--branch_name`          | Looker branch to work with.                                       | Git current branch |
| `--profile`              | Chrome profile used for Looker authentication.                    | `"Profile 1"`      |
| `--pull_active_branches` | Pull all active branches on the Looker project.                   | `false`            |
| `--merge_with_master`    | Merge selected branch with `master` before performing operations. | `false`            |

## Workflow Examples

```bash
# Example 1: Validate LookML of your current branch
looker_test_suite lint

# Example 2: Validate LookML of a specific branch
looker_test_suite lint --branch_name DR-123

# Example 3: Just checkout a branch (without validation)
looker_test_suite checkout --branch_name DR-123
```

## Important Notes

- **No Looker UI Required**: All operations are performed via command line - you never need to open Looker's web interface
- **Automatic Branch Switching**: The `lint` command automatically switches to your specified branch before validation
- **Chrome Integration**: This script works by automating Chrome browser interactions with Looker
- **Authentication**: Ensure your Chrome profile is authenticated with Looker (default: `"Profile 1"`, `"Profile 2"` or `"Default"`). To find your Chrome profile folder name: go to `chrome://version/` and check the "Profile Path" - the last part (e.g., `Profile 1`) is your folder name.
- **Development Mode**: The script automatically enters Looker's development mode when needed

