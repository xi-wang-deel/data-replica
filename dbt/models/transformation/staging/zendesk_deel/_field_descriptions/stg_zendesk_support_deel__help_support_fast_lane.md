# stg_zendesk_support_deel__help_support_fast_lane

## IDs

{% docs stg_zendesk_support_deel__help_support_fast_lane__id_row %}
Gsheet Primary Key
{% enddocs %}

## Strings

{% docs stg_zendesk_support_deel__help_support_fast_lane__requester %}
Escalation Requester
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__requester_department %}
Department of the requester. Normalized:  
- "N/A - from Zendesk" → "Support"  
- "N/A - from JIRA" → "L2 Ops"
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__reason_for_fast_lane %}
Reason provided for using the Fast Lane.
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__support_category %}
Support categorization:  
- "Company Trust" → Company Trust  
- Otherwise → Fast Lane
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__zendesk_link %}
Original Zendesk ticket/request link.
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__zendesk_ticket_link %}
Parsed Zendesk ticket ID from `zendesk_link`.
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__jira_link %}
Original JIRA issue link.
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__jira_issue_link %}
Parsed JIRA issue key from `jira_link`.
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__jira_assignee %}
JIRA issue assignee.
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__customer_email %}
Customer email address associated with the request.
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__admin_contract_link %}
Link to the admin contract related to the request.
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__issue_description %}
Description of the reported issue.
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__approver %}
Person who approved the request.
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__company_trust_source %}
Source information for Company Trust categorization.
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__company_trust_main_issue_driver %}
Main issue driver for Company Trust.
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__reviews_team_approval_status %}
Approval status from the Reviews Team.
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__rca %}
Root Cause Analysis notes.
{% enddocs %}

## Timestamps

{% docs stg_zendesk_support_deel__help_support_fast_lane__created_time %}
Timestamp when the escalation request was created.
{% enddocs %}

{% docs stg_zendesk_support_deel__help_support_fast_lane__approval_time %}
Timestamp when the escalation request was approved.
{% enddocs %}

