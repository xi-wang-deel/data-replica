# stg_deel_notifications__templates

{% docs stg_deel_notifications__templates__template_id %}
ID of the notification template.
{% enddocs %}

{% docs stg_deel_notifications__templates__created_by %}
Profile ID who created the template.
{% enddocs %}

{% docs stg_deel_notifications__templates__owner_id %}
ID of the owner for the template.
{% enddocs %}

{% docs stg_deel_notifications__templates__template_name %}
Name of the template.
{% enddocs %}

{% docs stg_deel_notifications__templates__template_description %}
Description of the template.
{% enddocs %}

{% docs stg_deel_notifications__templates__template_status %}
Status of the template. Can be `approved`, `pending_approval`, `draft`.
{% enddocs %}

{% docs stg_deel_notifications__templates__criticality %}
Indicates the importance of the template. Can be one of:
- `high`: requires immediate action due to operational, financial, safety, or legal impact (e.g. payment overdue)
- `medium`: important for user experience but not critical (e.g. expense requires clarification)
- `low`: general notifications with no significant impact (e.g. successful onboarding confirmation)
{% enddocs %}

{% docs stg_deel_notifications__templates__is_actionable %}
Flags if the template includes a clear call to action, such as "Sign Contract" or "Pay Now".
{% enddocs %}

{% docs stg_deel_notifications__templates__is_mandatory %}
Flags if the template is mandatory. These are system notifications that users cannot opt out of e.g. "Reset Password," "2FA"
{% enddocs %}

{% docs stg_deel_notifications__templates__is_digestible %}
Flags if the notification can be included in digest emails that combine multiple notifications.
{% enddocs %}

{% docs stg_deel_notifications__templates__has_sensitive_information %}
Flags if the email tamplate has sensitive information e.g. PII, financial, legal or health information.
{% enddocs %}

{% docs stg_deel_notifications__templates__is_enabled %}
Flags if the template is currently enabled.
{% enddocs %}

{% docs stg_deel_notifications__templates__delivery_type %}
Type of notification delivery.  
- `automated`: Sent automatically through product flows and rules.  
- `on_demand`: Manually sent by Deel teams for various use cases (e.g. compliance, operations, credit control, sales).
{% enddocs %}

{% docs stg_deel_notifications__templates__trigger_type %}
Recurrence of the notification e.g. once, weekly, instant or automatic.
{% enddocs %}

{% docs stg_deel_notifications__templates__event_name %}
Name of the Amplitude event when users are expected to complete an action by clicking on a button.
{% enddocs %}

{% docs stg_deel_notifications__templates__audiences %}
The target audience of the template, multiple audiences can be included.
{% enddocs %}

{% docs stg_deel_notifications__templates__audience_details %}
Detailed audience description for the notification.
{% enddocs %}

{% docs stg_deel_notifications__templates__is_deel_specific %}
Indicates if the template contains Deel-specific content that should not be sent to white-label organizations.
{% enddocs %}

{% docs stg_deel_notifications__templates__trigger_details %}
Detailed trigger description.
{% enddocs %}
