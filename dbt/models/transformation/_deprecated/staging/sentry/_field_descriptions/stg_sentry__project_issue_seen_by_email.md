# stg_sentry__project_issue_seen_by_email

{% docs stg_sentry__project_issue_seen_by_email__pk %}
Surrogate PK for the email record associated with a user who viewed the project issue.
{% enddocs %}

{% docs stg_sentry__project_issue_seen_by_email__project_issue_seen_by_email_id %}
The unique identifier for the email record associated with a user who viewed the project issue.
{% enddocs %}

{% docs stg_sentry__project_issue_seen_by_email__project_issue_id %}
The unique identifier for the project issue that the email record is associated with.
{% enddocs %}

{% docs stg_sentry__project_issue_seen_by_email__project_issue_seen_by_id %}
The unique identifier for the user who viewed the project issue and is associated with this email record.
{% enddocs %}

{% docs stg_sentry__project_issue_seen_by_email__project_issue_seen_by_email_email %}
The email address of the user associated with the project issue view event.
{% enddocs %}

{% docs stg_sentry__project_issue_seen_by_email___fivetran_deleted %}
A flag indicating whether the email record has been marked as deleted by Fivetran.
{% enddocs %}

{% docs stg_sentry__project_issue_seen_by_email__is_verified %}
Indicates whether the email address associated with the project issue view event is verified.
{% enddocs %}

{% docs stg_sentry__project_issue_seen_by_email___fivetran_synced %}
The timestamp indicating the last synchronization of this email record by Fivetran.
{% enddocs %}
