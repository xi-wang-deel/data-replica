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
> 🚨 Before you push your local commits to the remote branch and open a Pull Request, you should run local tests. CI runs cost money 💰 which gets quite expensive as the team gets bigger, so please execute these tests before you push to your remote branch and open a PR.

* For DBT changes, you should **always** build changes locally with a dbt build command
* After you validate your DBT changes, you should execute the local test suite
* Run `run_local_tests --parse` from any directory to execute the local test suite

For more details on installation and the different checks we include, [see here](../../orchestration/local_test_suite/README.md).


## Pull Requests

### PR guidelines
Here are some guidelines that are important to follow when opening up a PR. Following these guidelines will help the review process and make it faster. <br>
**It is in the developer's interest to follow these guidelines as much as possible as it helps the PR to be merged faster.** <br>

<details>
<summary> When creating a Pull Request, use a <code>draft</code> before the PR is ready for final review </summary><p></p>

Draft PRs allows us to have a place for collaborative work (commenting) before an approval is required. The Data Team has automations that **notify reviewers every hour** when a PR is marked `ready for review`.

See below for a screenshot of where the Draft option exists in Github UI.
<img width="530" alt="" src="https://github.com/letsdeel/data/assets/102390158/6f8f9fa8-119b-4856-8440-56859c87b01d">
</details> 

**Sharing specification doc before opening up a PR** <br> 
For big initiatives, or if the PR is expected to have some significant impacts, please share a specification doc beforehand to stakeholders and people who will review the PR. 
* This doc might be as simple as a 1 page document with the explanation of why the change is needed and the approach that is evaluated. 
* As there might be several ways of implementing a given change, you should validate the approach before implementing it. 
* The PR review stage should be about validating the actual implementation of a unit of work, it should not be about discussing the design choices. This conversation should happen before opening up the PR, hence the spec doc. <br>
This quick additional step is crucial as it will make the PR review much faster, and will avoid having sometimes-not-pleasant back and forth discussions in the PR comments. 
If you need to share the spec doc to the data platform team you can either share it on Slack (in a `data_ae_` channel), or discuss it live during one of the daily AE Office Hours (slots can de found in the AE team members' calendar: Elijah Evans, Trevor Prahigian, Thomas Couzineau).


**Adding comments in code** <br>
When applying a specific logic in the code add a comment that explains _**WHY**_ this logic is implemented. <br>
For dbt models, the `.md` files should contain _**WHAT**_ logic is implemented - the _**WHY**_ should be explained in a code comment. 
Bear in mind that all code that is written will be at some point refactored in the future, most probably by someone else. Make this person a favor and be kind to them by making their life easier.


**PR length and splitting units of work into separate PRs**
* General rule: the smaller the PR, the quicker it is merged 
* If several units of work are independent of each other they should be implemented into separate PRs: 
2 smaller PRs are easier to review (and therefore can be merged quicker) than a single PR that contain the same exact changes.
For instance the PR review might lead to a longer discussion about one unit of work. Although the other unit of work is ready to be merged it is blocked as long as the discussion on the first unit of work is not finished.
* Rule of thumb: most PRs should change a maximum of 5-6 files. If it is more than that you likely want to split it into several PRs
* It is perfectly acceptable to “chain” PRs, meaning that several PRs are created and need to be merged one after the other. Just reference the PRs links in the description.
* We usually want to avoid having PRs that mix core and non-core dbt changes, as the review process is not the same.



### PR Titles
The naming convention of a PR title is important for our code readability. Most of the time, PR title will end up as the commit message, having a consistent format of PR title and commit message improve our code quality and maintainability.

The format of the PR starts with a semantic category of a PR, it's one of the following:
- `feat`: (new feature for the user, not a new feature for build script)
- `refactor`: (refactoring production code, eg. renaming a variable)
- `fix`: (bug fix for the user, not a fix to a build script)
- `docs`: (changes to the documentation)
- `style`: (formatting, missing semi colons, etc; no production code change)
- `test`: (adding missing tests, refactoring tests; no production code change)
- `chore`: (updating grunt tasks etc; no production code change)

PR Title Format: `<prefix>: <JIRA-ticket-number> <summary>`
* The prefix must be followed by a colon `:` and a space. 
* The JIRA ticket number should start with the uppercase abbreviation of the JIRA project. 
* A brief summary should follow the ticket number. 
* The PR title should be greater than 17 characters.

Reserved Characters:
The PR title must not contain the following reserved characters [ `(` , `)`, `#` ], these characters
are used on CI/CD automation, and you'll not be able to merge PRs containing these characters.

A valid example is `feat: DP-748 Add PR title validator`

<details>
<summary> See here for examples of invalid PR Titles, and reasons why.</summary><p></p>

* `chore/dp-123` Using / instead of :, and no summary. 
* `fix: DP-123Update file` - missing space between JIRA ticket number and summary.
* `fix:DP-123 Update file` - missing space between prefix & : and JRIA ticket number.
* `release: DP-123 release changes` - release is not a valid prefix.
</details> 

### PR Templates
It is important to apply and fill out the proper PR template for your dbt and Looker. This is to guide the reviewer and provide all nexecrrary details to complete a review. This can include a summary of the PR purpose, detailed breakdown of changes, QC results, and links to relevant information.
* Link to the [dbt PR template](https://github.com/letsdeel/data/blob/master/.github/PULL_REQUEST_TEMPLATE/dbt_template_a.md)
* Link to the [Looker PR template](https://github.com/letsdeel/data/blob/master/.github/PULL_REQUEST_TEMPLATE/looker_template_a.md)

* In the PR it is required to record a description/summary of changes. 
  * See below for a link to our team’s template. 

### PR Labels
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





## CI/CD
On the creation of a Pull Request, we run GitHub Actions to execute our PR Workflows.
* [pr.yaml](../../.github/workflows/pr.yaml)
  * This workflow executes a number of jobs, including the dbt build, SQL lint, and dbt Checks.
  * One of the jobs executed is the [run_dbt_checks](../../orchestration/run_dbt_checks_pkg/README.md) script.
    * You can find more information about the individual [dbt checks here](../../orchestration/dbt_test/README.md). 
    * During the CI execution, we set up two steps depending on the type of dbt check (error or warning).
      * We only require errors checks to pass.
  * This workflow is triggered on a commit to the remote branch.
* [pr-title-validator.yaml](../../.github/workflows/pr.yaml)
  * This workflow executes the [pr_title_check.py](../../orchestration/pr_title_check/pr_title_check.py) which validates the constraints defined in the [PR Titles](README.md#PR-Titles) section above.
  * This workflow is triggers on any edit to a PR.

## Merging
* Our repository only enables a `squash & merge` strategy. 
  * A squash & merge is meant to simplify and summarize the commits that have taken place in your feature branch, yet the operation itself creates no commit at all. This is meant to reduce clutter in the GitHub history. 
  * Additionally, a squash & merge has the benefit of reverting a commit as a single package.
* After merging the code change, we execute a [push.yaml](../../.github/workflows/pr.yaml) workflow to compile our dbt project and sync the code changes to S3.
  * After this is complete, the code will be available for the next airflow execute / or via the Adhoc DAG.
