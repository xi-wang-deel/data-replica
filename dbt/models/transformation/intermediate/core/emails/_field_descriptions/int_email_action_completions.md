# int_email_action_completions

{% docs int_email_action_completions__has_action_completed %}
True if the user completed the expected action within 60 minutes of receiving the actionable email.
{% enddocs %}

{% docs int_email_action_completions__action_completed_at %}
Timestamp of the first matching Amplitude event within 60 minutes of the email being sent.
{% enddocs %}
