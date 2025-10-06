## base_zendesk_ops_slack_alerts_log

## IDs

{% docs base_zendesk_ops_slack_alerts_log__unique_key %}
Model Primary Key
{% enddocs %}

{% docs base_zendesk_ops_slack_alerts_log__zendesk_ticket_id %}
The identifier for the associated Zendesk ticket. Could contain duplicates.
{% enddocs %}

## Strings

{% docs base_zendesk_ops_slack_alerts_log__slack_message %}
A formatted and compiled message with the content of the follow-up alert to be sent to Slack.
{% enddocs %}

{% docs base_zendesk_ops_slack_alerts_log__ops_alert_type %}
Specifies the type of operational alert triggering the notification.
{% enddocs %}

{% docs base_zendesk_ops_slack_alerts_log__ops_platform%}
Specifies the operational platform that triggered the alert. In this case: Zendesk.
{% enddocs %}
