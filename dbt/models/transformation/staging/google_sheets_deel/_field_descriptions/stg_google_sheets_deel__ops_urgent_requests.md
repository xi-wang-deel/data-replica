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

{% docs stg_google_sheets_deel_ops_urgent_requests___fivetran_synced %}
Indicates when the record was last synced with Fivetran, ensuring data consistency and freshness.
{% enddocs %}