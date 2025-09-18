# stg_github_stream__repositories

{% docs stg_github_stream__repositories__id %}
The GitHub GraphQL node ID for the repository. This is GitHub's internal identifier for the repository object.
{% enddocs %}

{% docs stg_github_stream__repositories__description %}
The description of the repository as provided by the repository owner. Can be null if no description is set.
{% enddocs %}

{% docs stg_github_stream__repositories__name %}
The name of the repository (e.g., 'my-awesome-project'). This is the repository name without the owner/organization prefix.
{% enddocs %}

{% docs stg_github_stream__repositories__url %}
The GitHub web URL where this repository can be viewed in the browser.
{% enddocs %}

{% docs stg_github_stream__repositories__forkcount %}
The total number of times this repository has been forked by other users.
{% enddocs %}

{% docs stg_github_stream__repositories__stargazercount %}
The total number of users who have starred this repository.
{% enddocs %}

{% docs stg_github_stream__repositories__isprivate %}
Boolean indicating whether this repository is private (true) or public (false).
{% enddocs %}

{% docs stg_github_stream__repositories__createdat %}
The timestamp when the repository was first created on GitHub.
{% enddocs %}

{% docs stg_github_stream__repositories__updatedat %}
The timestamp when the repository was last updated (last commit, settings change, etc.).
{% enddocs %}

{% docs stg_github_stream__repositories__defaultbranchref %}
JSON object containing information about the default branch of the repository. Includes branch name and other branch details.
{% enddocs %}

{% docs stg_github_stream__repositories__primarylanguage %}
JSON object containing information about the primary programming language used in this repository. Includes language name and other language details.
{% enddocs %}
