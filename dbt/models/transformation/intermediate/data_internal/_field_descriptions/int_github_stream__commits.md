# int_github_stream__commits

{% docs int_github_stream__commits__repository_id %}
The GitHub GraphQL node ID of the repository where this commit was made. Extracted from the repository JSON object.
{% enddocs %}

{% docs int_github_stream__commits__author_email %}
The email address of the person who authored the changes in this commit. Extracted from the author JSON object.
{% enddocs %}

{% docs int_github_stream__commits__author_name %}
The name of the person who authored the changes in this commit. Extracted from the author JSON object.
{% enddocs %}

{% docs int_github_stream__commits__files_changed %}
The total number of files that were modified, added, or deleted in this commit. Renamed from changedfiles for clarity.
{% enddocs %}

{% docs int_github_stream__commits__commit_ref %}
The branch or tag name where this commit was made. Renamed from ref for clarity.
{% enddocs %}

{% docs int_github_stream__commits__commit_sha %}
The Git object ID (SHA) of the commit. This is the unique identifier for the commit in the Git repository. Renamed from oid for clarity.
{% enddocs %}

{% docs int_github_stream__commits__commit_url %}
The GitHub web URL where this commit can be viewed in the browser. Renamed from url for clarity.
{% enddocs %}

{% docs int_github_stream__commits__committer_email %}
The email address of the person who committed the changes. Extracted from the committer JSON object.
{% enddocs %}

{% docs int_github_stream__commits__committer_name %}
The name of the person who committed the changes. Extracted from the committer JSON object.
{% enddocs %}

{% docs int_github_stream__commits__lines_added %}
The number of lines added in this commit. Renamed from additions for clarity.
{% enddocs %}

{% docs int_github_stream__commits__lines_changed %}
The total number of lines changed (added + deleted) in this commit. This is a calculated field.
{% enddocs %}

{% docs int_github_stream__commits__lines_deleted %}
The number of lines deleted in this commit. Renamed from deletions for clarity.
{% enddocs %}

{% docs int_github_stream__commits__message_body %}
The full commit message including the detailed description (excluding the headline). Renamed from messagebody for clarity.
{% enddocs %}

{% docs int_github_stream__commits__message_headline %}
The first line of the commit message, typically used as a summary or title of the commit. Renamed from messageheadline for clarity.
{% enddocs %}

{% docs int_github_stream__commits__n_parent_commits %}
The number of parent commits this commit has. Extracted from the parents JSON object totalCount field.
{% enddocs %}

{% docs int_github_stream__commits__repository_name %}
The name of the repository where this commit was made. Extracted from the repository JSON object.
{% enddocs %}

{% docs int_github_stream__commits__resource_path %}
The GitHub API resource path for accessing this commit via the GraphQL API. Renamed from resourcepath for clarity.
{% enddocs %}

{% docs int_github_stream__commits__authored_at %}
The timestamp when the changes were authored. Extracted from the author JSON object date field.
{% enddocs %}

{% docs int_github_stream__commits__committed_at %}
The timestamp when the commit was created (when the commit was made locally). Renamed from committeddate for clarity.
{% enddocs %}

{% docs int_github_stream__commits__pushed_date %}
The timestamp when this commit was pushed to the repository. Can be null for commits that haven't been pushed yet. Renamed from pusheddate for clarity.
{% enddocs %}