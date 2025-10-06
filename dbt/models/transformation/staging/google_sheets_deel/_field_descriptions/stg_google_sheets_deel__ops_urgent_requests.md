# stg_google_sheets_deel__ops_urgent_requests

{% docs stg_google_sheets_deel_ops_urgent_requests__urgent_request_id %}
google sheet row number
{% enddocs %}

{% docs stg_google_sheets_deel_ops_urgent_requests__urgent_request_escalation_reason %}
The reason for escalating the issue into the urgent request workflow. It helps categorize and track the escalation rationale.
{% enddocs %}

{% docs stg_google_sheets_deel_ops_urgent_requests__urgent_request_root_cause %}
The primary cause or reason identified for the urgent request. This field helps in understanding the underlying issue that led to the urgent request, providing insights into recurring problems or critical areas needing attention.
{% enddocs %}

{% docs stg_google_sheets_deel_ops_urgent_requests__urgent_request_team %}
Identifies the team handling the urgent request. It ensures proper accountability and tracking for resolution.
{% enddocs %}

{% docs stg_google_sheets_deel_ops_urgent_requests__urgent_request_slack_link %}
The link to the Slack thread where the request is being handled. It facilitates displaying the thread in Looker.
{% enddocs %}

{% docs stg_google_sheets_deel_ops_urgent_requests__urgent_request_created_at %}
Timestamp indicating when the urgent request was created in the slack channel.
{% enddocs %}

{% docs stg_google_sheets_deel_ops_urgent_requests__urgent_request_first_reply_at %}
Timestamp for the first response to the urgent request. This tracks the First Response Time (FRT), which is the first button the team presses or first message left in the thread depending on the workflow setup.
{% enddocs %}

{% docs stg_google_sheets_deel_ops_urgent_requests__urgent_request_resolved_at %}
Timestamp for the resolution to the urgent request. This tracks the Total Resolution Time (FRT), which is the second or last button the team presses depending on the workflow setup.
{% enddocs %}

{% docs stg_google_sheets_deel_ops_urgent_requests__urgent_request_reassignment_count %}
The number of times this urgent request was reassigned between team members or departments. This helps track complex cases that require multiple handoffs and can indicate workflow inefficiencies or complexity.
{% enddocs %}

{% docs stg_google_sheets_deel_ops_urgent_requests__urgent_request_is_non_urgent %}
Boolean flag indicating whether this request was incorrectly categorized as urgent. This helps identify false positives in the urgent request workflow and can be used to improve triage processes.
{% enddocs %}

{% docs stg_google_sheets_deel_ops_urgent_requests__has_jira_zendesk_ticket %}
Boolean flag indicating whether a Jira or Zendesk ticket has been created for this urgent request. This helps track which requests have formal tickets for resolution tracking and escalation purposes. Returns true when the source field contains 'Yes', false otherwise.
{% enddocs %}

{% docs stg_google_sheets_deel_ops_urgent_requests__urgent_request_priority %}
The priority level assigned to the urgent request, helping categorize urgency and prioritize resolution efforts.
{% enddocs %}

{% docs stg_google_sheets_deel_ops_urgent_requests__urgent_request_submitted_by %}
The email of the person who submitted the urgent request, providing accountability and contact information for follow-up.
{% enddocs %}

{% docs stg_google_sheets_deel_ops_urgent_requests__urgent_request_country %}
The country where the urgent request originated from. Null for many records, as not all teams are required to use it and it was released on Sep-25.
{% enddocs %}

{% docs stg_google_sheets_deel_ops_urgent_requests___fivetran_synced %}
Indicates when the record was last synced with Fivetran, ensuring data consistency and freshness.
{% enddocs %}