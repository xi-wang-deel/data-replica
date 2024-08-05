# GitHub Guidelines

## Intro
This document provides a process standard for utilizing GitHub on the Data team at Deel. The goal of this standard is to have a single workflow that we all follow and benefit from. In specific, the process of Pull Request creation and review - we aim to increase efficiency by aggregating information in a single place.

## Branches
When creating a branch in Github, the following guidelines need to be followed:
* Changes on a branch should center around a single focus. The scope of that focus may be larger, but the general topic of changes should all be related. 
* Branches should include a JIRA `DR-#` key in the branch name. This is to integrate with Jira UI so all changes are easily tracked. 

<details>
<summary> See example implementation of JIRA <> Github Integration </summary><p></p>

* When creating your branch name, first check for the JIRA issue ID containing the requested change. 
  * Simply, incorporate that issue ID in the name like so, `DR-7727_vitally_count_countries_3_eor` 
  * See below for the integration in the JIRA UI.
  * <img width="376" alt="" src="https://github.com/letsdeel/data/assets/102390158/833b46c1-7684-4e97-8f15-2b58a62e0261">
</details>

## Commits
Commit messages should be descriptive. The more precise and descriptive commit messages allow the Review process for PRs to run a lot faster.
* Use imperative language with details/context, and avoid using generic commits that will not provide insights at a later date. 
  * For example
    * A poor commit message may look like — `Fixing error` 
    * Instead, provide as much context as possible using the minimal number of characters to help in future investigations — `Fix parsing error of fees JSON field`
* Commit large-scale changes in batches utilizing the local commit button in PyCharm. 
  * Select the files to commit for a specific section, and specify a detailed message about those file changes.
  * Benefits to this process include the simplification to the review process in which changes are organized by layer. Additionally, this makes it easier to write descriptions for bigger PRs where you can more commonly forget each change made. 

## Local Tests
Before you push your local commits to the remote branch in Github or open a Pull Request, you should run local tests. 
* For DBT changes, you should always build changes locally with a dbt build command
* After you validate your DBT changes, you should execute the local test suite
  * To install the local test suite, follow these steps from your terminal
    * Navigate to `/data`
    * Run `pip install -e .`
    * Now you can run `run_local_tests` from any directory
  * This will run two types of tests
    * Sqlfluff lint on your changed dbt files
    * DBT CI checks

## Pull Requests
<details>
<summary> When creating a Pull Request, use a <code>draft</code> before the PR is ready for final review </summary><p></p>

See below for a screenshot of where the Draft option exists in Github UI.
<img width="530" alt="" src="https://github.com/letsdeel/data/assets/102390158/6f8f9fa8-119b-4856-8440-56859c87b01d">
</details> 

* Draft PRs allows us to have a place for collaborative work (commenting) before an approval is required. The Data Team has automations that **notify reviewers every hour** when a PR is marked `ready for review`.
* Include the JIRA key for the branch in the PR name for compliance reasons. 
* In the PR it is required to record a description/summary of changes. 
  * See below for a link to our team’s template. 
* Add labels to your PR to help provide context around the type of changes and in what system they took place. 
  * `dbt`, `looker`, `airflow`, and `python`

## Review Process
* For instances where there is a change to the logic of a model - it is a best practice to have both, an Analytics Engineer and an Analyst in that domain, review the code changes and PR database. 
  * If only a Looker change is executed, there is no need for an Analytics Engineer to review. Similarly, if there is a dbt change with no updates to model logic, an Analyst review should not be required.
* For Analytics Engineers, there is a specified process for PR reviews:
  * If a PR contains changes to models in the `dbt` path, then we automate an assignee for review from the AE team.
  * We are notified hourly about pending reviews in a Slack Channel.
* Pull requests should be posted to the [#data_team_pull_requests](https://letsdeel.slack.com/archives/C042220D28M) Slack channel for visibility to the team.

### Comments
* If you have any comments to make, use GitHub to communicate. 
  * It’s slower than Slack, but it will persist and is much easier to find in the future, especially if we migrate to a different service for communication. 
  * Also, you can highlight specific snippets of code and suggest commits to make.

## Merging
* When merging your branch back to master, make sure to `squash & merge`. 
  * A squash & merge is meant to simplify and summarize the commits that have taken place in your feature branch, yet the operation itself creates no commit at all. This is meant to reduce clutter in the GitHub history. 
  * Additionally, a squash & merge has the benefit of reverting a commit as a single package.

## PR Templates
* Link to the [dbt PR template](https://github.com/letsdeel/data/blob/master/.github/PULL_REQUEST_TEMPLATE/dbt_template_a.md)
* Link to the [Looker PR template](https://github.com/letsdeel/data/blob/master/.github/PULL_REQUEST_TEMPLATE/looker_template_a.md)
