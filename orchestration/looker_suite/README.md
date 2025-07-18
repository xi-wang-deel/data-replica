# Looker CLI Suite


A suite of tools and scripts for interacting with Looker via its reverse-engineered API, enabling streamlined workflows directly from the command line.

## Overview

This repository provides a CLI utility to:

- **Checkout Looker Branch**
- **Validate LookML Code**

## Commands

### 1. Checkout Branch

Switches Looker to the specified branch.

```bash
looker_test_suite checkout
```

### 2. Lint LookML

Switches to the specified branch and runs LookML lint checks.

```bash
looker_test_suite lint
```

## Common Parameters

All commands support the following parameters:

- `--branch_name`: (Optional) The Looker branch to work with. Defaults to current Git branch if not specified.
- `--profile`: (Optional) Chrome profile to use for authentication. Defaults to `"Profile 1"`.
- `--pull_active_branches`: (Optional) Pull all active branches on the Looker project. Defaults to `false`.
- `--merge_with_master`: (Optional) Automatically merge the selected branch with master before performing operations. Defaults to `false`.


## Notes
- This script only works if you are using Looker with Chrome.
- Ensure your Chrome profile is set up and authenticated with Looker, default for authentication is `"Profile 1"`. To find your Chrome profile folder name, go to `chrome://version/` and check the "Profile Path", the last part (e.g., `Profile 1`) is your folder name.
- If no branch is specified, the tool defaults to using your current Git branch
- If not already in development mode, the script will automatically enter dev mode before switching branches
- Linting always checks out the specified branch before running validation


