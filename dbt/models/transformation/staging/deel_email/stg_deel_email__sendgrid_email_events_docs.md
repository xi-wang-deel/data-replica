{% docs stg_salesforce_deel_email_sendgrid_email_events__email_event_id %}
Identifier for an email event (send, open, etc.) from Sendgrid
{% enddocs %}

{% docs stg_salesforce_deel_email_sendgrid_email_events__recipient_email_address %}
The email address that received an email from Sendgrid
{% enddocs %}

{% docs stg_salesforce_deel_email_sendgrid_email_events__message_id %}
Identifier of a "message", can be used to tie a chain of individual messages together
{% enddocs %}

{% docs stg_salesforce_deel_email_sendgrid_email_events__email_event_type %}
Type of email event, typically one of:
- deferred
- processed
- bounce
- delivered
- open
- click
- dropped
- group_unsubscribe
- unsubscribe
- spamreport
- group_resubscribe
{% enddocs %}

{% docs stg_salesforce_deel_email_sendgrid_email_events__created_at %}
The time an email event happened
{% enddocs %}
