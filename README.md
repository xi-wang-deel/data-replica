# Data Repository
Core repository for Deel data platform and analytics.

## Contributing
If you want to contribute to this repo and make it better, your help is very welcome. We welcome anyone to open a PR here to suggest a change.

## Access & Configuration
See below for a Data Team guide for accessing and configuring various tools, including Palo Alto VPN, GitHub, dbt, and more.
* [Data Team Tools Setup](https://wiki.deel.network/i/6186)

## Helpful Links
We store different Guidelines within our repository for guiding the team on best practices and standards. See below for a list of team-wide guidelines.
* [GitHub Guidelines](standards/github/README.md)
* [Analytics Engineering Guidelines](standards/analytics_engineering/README.md) 

## Command Line Tools
See below for a variety of command line tools available within the project.
* [run_local_tests](orchestration/local_test_suite/README.md): a command to execute a combined suite of tests, including SQL lint, Python Lint, and dbt Checks
* [run_dbt_nodes](orchestration/run_dbt_nodes_pkg/README.md): a command to execute a build/run/test command against all changed files locally
* [run_dbt_checks](orchestration/run_dbt_checks_pkg/README.md): a command to execute dbt validation checks across a given list of files, file path, or local changes