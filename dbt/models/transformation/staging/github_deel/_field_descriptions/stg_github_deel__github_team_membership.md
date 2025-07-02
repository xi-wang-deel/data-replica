# stg_github_deel__github_team_membership

{% docs stg_github_deel__github_team_membership__user_id %}
The unique identifier of the user who is a member of the team.
{% enddocs %}

{% docs stg_github_deel__github_team_membership__team_id %}
The unique identifier of the GitHub team to which the user belongs.
{% enddocs %}

{% docs stg_github_deel__github_team_membership__unique_key %}
Surrogate key generated from `team_id` and `user_id` to uniquely identify the membership.
{% enddocs %}

{% docs stg_github_deel__github_team_membership___fivetran_synced %}
Timestamp when the membership record was last synced by Fivetran.
{% enddocs %}