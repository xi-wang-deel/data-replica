## alert_jira_audit_log_changes

{% docs alert_jira_audit_log_changes__created %}
The timestamp when the Jira audit log event was created. This field is used to track changes and is filtered for events that occurred the previous day.
{% enddocs %}

{% docs alert_jira_audit_log_changes__category %}
The category of the Jira audit log event. It can include values such as 'projects', 'workflows', 'applications', 'notifications', and 'custom field context'.
{% enddocs %}

{% docs alert_jira_audit_log_changes__user_name %}
The username of the user who triggered the audit log change. This is used to identify who made the modification.
{% enddocs %}

{% docs alert_jira_audit_log_changes__summary %}
A brief summary or description of the change event. It provides a high-level overview of what was modified in the Jira system.
{% enddocs %}

{% docs alert_jira_audit_log_changes__objectitem %}
The object or item associated with the change event, such as a project, workflow, or other Jira configuration.
{% enddocs %}

{% docs alert_jira_audit_log_changes__associateditems %}
Any other associated items or entities that were impacted by the change, providing context for the modification.
{% enddocs %}

{% docs alert_jira_audit_log_changes__changedvalues %}
The values that were altered as part of the audit log event. This helps identify specific changes in the configuration or workflow.
{% enddocs %}
