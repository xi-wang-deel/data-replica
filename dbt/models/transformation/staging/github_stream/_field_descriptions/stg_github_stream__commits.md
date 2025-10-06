# stg_github_stream__commits

{% docs stg_github_stream__commits__unique_key %}
Surrogate key generated from ref and id to uniquely identify each commit record.
{% enddocs %}

{% docs stg_github_stream__commits__oid %}
The Git object ID (SHA) of the commit. This is the unique identifier for the commit in the Git repository.
{% enddocs %}

{% docs stg_github_stream__commits__id %}
The GitHub GraphQL node ID for the commit. This is GitHub's internal identifier for the commit object.
{% enddocs %}

{% docs stg_github_stream__commits__url %}
The GitHub web URL where this commit can be viewed in the browser.
{% enddocs %}

{% docs stg_github_stream__commits__resourcepath %}
The GitHub API resource path for accessing this commit via the GraphQL API.
{% enddocs %}

{% docs stg_github_stream__commits__messageheadline %}
The first line of the commit message, typically used as a summary or title of the commit.
{% enddocs %}

{% docs stg_github_stream__commits__pusheddate %}
The timestamp when this commit was pushed to the repository. Can be null for commits that haven't been pushed yet.
{% enddocs %}

{% docs stg_github_stream__commits__ref %}
The branch or tag name where this commit was made. This identifies which branch the commit belongs to.
{% enddocs %}

{% docs stg_github_stream__commits__messagebody %}
The full commit message including the detailed description (excluding the headline).
{% enddocs %}

{% docs stg_github_stream__commits__deletions %}
The number of lines deleted in this commit.
{% enddocs %}

{% docs stg_github_stream__commits__additions %}
The number of lines added in this commit.
{% enddocs %}

{% docs stg_github_stream__commits__changedfiles %}
The total number of files that were modified, added, or deleted in this commit.
{% enddocs %}

{% docs stg_github_stream__commits__committeddate %}
The timestamp when the commit was created (when the commit was made locally).
{% enddocs %}

{% docs stg_github_stream__commits__committer %}
JSON object containing information about who committed the changes (name, email, date). This is typically the person who ran the git commit command.
{% enddocs %}

{% docs stg_github_stream__commits__parents %}
JSON object containing information about parent commits. Includes totalCount indicating how many parent commits this commit has.
{% enddocs %}

{% docs stg_github_stream__commits__repository %}
JSON object containing information about the repository where this commit was made. Includes repository ID and name.
{% enddocs %}

{% docs stg_github_stream__commits__author %}
JSON object containing information about who authored the changes (name, email, date). This is typically the person who wrote the code.
{% enddocs %}
