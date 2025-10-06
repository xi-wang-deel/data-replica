# stg_deel_notifications__notifications

{% docs stg_deel_notifications__notifications__notification_id %}
ID for the notification.
{% enddocs %}

{% docs stg_deel_notifications__notifications__template_version_id %}
ID of the template version used for this notification.
{% enddocs %}

{% docs stg_deel_notifications__notifications__profile_id %}
ID of the profile who received the notification.
{% enddocs %}

{% docs stg_deel_notifications__notifications__organization_id %}
ID of the organization associated with the notification.
{% enddocs %}

{% docs stg_deel_notifications__notifications__recipient_email %}
Email address of the notification recipient.
{% enddocs %}

{% docs stg_deel_notifications__notifications__channel %}
Channel through which the notification was sent. Can be one of: 'in app', 'mobile push', 'instant email', 'slack'.
{% enddocs %}

{% docs stg_deel_notifications__notifications__is_recipient_deel %}
Indicates whether the notification recipient has Deel domain.
{% enddocs %}

{% docs stg_deel_notifications__notifications__notification_scheduled_at %}
Timestamp when the notification was scheduled to be sent.
{% enddocs %}

{% docs stg_deel_notifications__notifications__sent_at %}
Timestamp when the notification was actually sent.
{% enddocs %}

{% docs stg_deel_notifications__notifications__seen_at %}
Timestamp when the notification was seen by the recipient.
{% enddocs %}

{% docs stg_deel_notifications__notifications__notification_created_at %}
Timestamp when the notification record was created.
{% enddocs %}

{% docs stg_deel_notifications__notifications__notification_updated_at %}
Timestamp when the notification record was last updated.
{% enddocs %}

{% docs stg_deel_notifications__notifications__parameters %}
JSON object, value of parameters required by the template.
{% enddocs %}

{% docs stg_deel_notifications__notifications__email_options %}
JSON object containing email-specific options to override default sending settings.
{% enddocs %}
