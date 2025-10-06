# stg_github_deel__github_pull_request


{% docs stg_github_deel__pull_request__pull_request_id %}
Unique identifier for the pull request.
{% enddocs %}

{% docs stg_github_deel__pull_request__issue_id %}
ID of the issue associated with the pull request, if any.
{% enddocs %}

{% docs stg_github_deel__pull_request__head_user_id %}
GitHub user ID who created the head (source) branch of the pull request.
{% enddocs %}

{% docs stg_github_deel__pull_request__head_repo_id %}
GitHub repository ID for the head (source) branch of the pull request.
{% enddocs %}

{% docs stg_github_deel__pull_request__base_user_id %}
GitHub user ID who owns the base (target) branch of the pull request.
{% enddocs %}

{% docs stg_github_deel__pull_request__base_repo_id %}
GitHub repository ID for the base (target) branch of the pull request.
{% enddocs %}

{% docs stg_github_deel__pull_request__merge_commit_sha %}
SHA of the commit that resulted from merging the pull request.
{% enddocs %}

{% docs stg_github_deel__pull_request__unique_key %}
Unique key used for deduplication or primary key logic in the staging model.
{% enddocs %}

{% docs stg_github_deel__pull_request__head_label %}
Label of the head branch in the pull request, in the format `user:branch`.
{% enddocs %}

{% docs stg_github_deel__pull_request__head_ref %}
Name of the head branch for the pull request.
{% enddocs %}

{% docs stg_github_deel__pull_request__head_sha %}
SHA hash of the latest commit in the head branch when the pull request was created.
{% enddocs %}

{% docs stg_github_deel__pull_request__base_sha %}
SHA hash of the latest commit in the base branch when the pull request was created.
{% enddocs %}

{% docs stg_github_deel__pull_request__base_label %}
Label of the base branch in the pull request, in the format `user:branch`.
{% enddocs %}

{% docs stg_github_deel__pull_request__base_ref %}
Name of the base branch for the pull request.
{% enddocs %}

{% docs stg_github_deel__pull_request__is_draft %}
Boolean indicating whether the pull request is in draft status.
{% enddocs %}

{% docs stg_github_deel__pull_request__created_at %}
Timestamp of when the pull request was created.
{% enddocs %}

{% docs stg_github_deel__pull_request__updated_at %}
Timestamp of the last update to the pull request.
{% enddocs %}

{% docs stg_github_deel__pull_request__closed_at %}
Timestamp of when the pull request was closed, if applicable.
{% enddocs %}

{% docs stg_github_deel__pull_request___fivetran_synced %}
Timestamp of the last sync by Fivetran.
{% enddocs %}



