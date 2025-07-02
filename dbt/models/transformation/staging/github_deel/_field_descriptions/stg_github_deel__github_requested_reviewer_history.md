# stg_github_deel__github_requested_reviewer_history

{% docs stg_github_deel__github_requested_reviewer_history__pull_request_id %}
The unique identifier of the pull request for which a reviewer was requested.
{% enddocs %}

{% docs stg_github_deel__github_requested_reviewer_history__actor_id %}
The ID of the user who initiated the reviewer request event.
{% enddocs %}

{% docs stg_github_deel__github_requested_reviewer_history__requested_id %}
The ID of the user or team who was requested as a reviewer.
{% enddocs %}

{% docs stg_github_deel__github_requested_reviewer_history__unique_key %}
A generated surrogate key combining pull request ID, actor ID, requested ID, and creation timestamp to uniquely identify each reviewer request event.
{% enddocs %}

{% docs stg_github_deel__github_requested_reviewer_history__requested_reviewer_type %}
The type of reviewer requested (e.g., "User", "Team").
{% enddocs %}

{% docs stg_github_deel__github_requested_reviewer_history__is_removed %}
Boolean flag indicating whether the reviewer request was later removed.
{% enddocs %}

{% docs stg_github_deel__github_requested_reviewer_history__created_at %}
The timestamp when the reviewer request was created.
{% enddocs %}

{% docs stg_github_deel__github_requested_reviewer_history___fivetran_synced %}
The timestamp when the row was last synced by Fivetran.
{% enddocs %}




