# Local Testing Suite

## Intro
Before you push your local commits to the remote branch in Github or open a Pull Request, you should run local tests. CI runs cost money which gets quite expensive as the team gets bigger, so please execute these tests before you push to your remote branch and open a PR
* For DBT changes, you should **always** build changes locally with a dbt build command
* After you validate your DBT changes, you should execute the local test suite

## Local Setup
The requirements for the local test suite are auto installed via the `makefile`, you can find more information on that process [here](https://wiki.deel.network/i/6186#set-up-a-local-python-virtual-environment).

If you need to install the requirements manually, follow these steps from your terminal:
1. Navigate to `/data`
2. Run `pip install -e .`
3. You can run `run_local_tests` from anywhere within the `/data` repository


## Testing Details
The local test suite is executed against modified files on your local branch, specifically:
* Files that have been modified compared to the master branch
* New files that aren't yet tracked by Git

The following tests are executed during the local testing suite:
1. **Python Lint** - see details [here](https://docs.google.com/document/d/19V7iF4eOlyeDaBDg1PFdgfGVL-wtVMI22Mnx7opHVT4/edit#heading=h.q7w91ncz7soa) about BlackConnect tooling
2. **SQL Lint** - see details [here](../../standards/analytics_engineering/documents/formatting_and_validation.md) for local command
3. **run dbt checks** - see package details [here](../../orchestration/run_dbt_checks_pkg/README.md) for executing a collection of dbt checks (errors + warnings) 
   1. See details [here](../dbt_test/README.md) about each individual check
4. **dbt Impact Analysis** - see details [here](../../standards/analytics_engineering/documents/documentation_and_tests.md) about this system

Note, some of our tests require an updated manifest. If you have not built all models locally, utilize `run_local_tests --parse` to first update the manifest before execution of the tests.

### Optional Arguments
| Option         | Description                                                                         |
|----------------|-------------------------------------------------------------------------------------|
| `-p, --parse`  | Execute a dbt parse prior to test execution                                          |
| `-f, --fix`    | Run the SQL Fluff Fix command to apply fixes to all fixable linting errors           |
| `-i, --impact` | Execute the impact analysis check to compare aggregations between local and production environments |


## Conclusion
This testing suite is intended to drive efficiency during our development process. Please be sure to utilize this process locally before pushing remotely and opening a PR. If you have any questions or possible improvements, please feel free to reach out to the @data-platform-oncall-engineers! 
