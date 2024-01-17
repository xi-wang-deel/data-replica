# manual_vs_product_background_checks

{% docs  manual_vs_product_background_checks__background_check_id %}
Unique identifier for background check
{% enddocs %}

{% docs  manual_vs_product_background_checks__status %}
status of the background check
{% enddocs %}

{% docs  manual_vs_product_background_checks__created_at %}
date in which the background check was created
{% enddocs %}

{% docs  manual_vs_product_background_checks__type %}
flag which indiciates whether the background check was part done manually or automatically through Deel/Certn
{% enddocs %}

## historical_users_2fa

{% docs  historical_users_2fa__historical_user_2fa_id%}
unique surrogate key
{% enddocs %}

{% docs historical_users_2fa__user_id %}
the user_id that corresponds to the user signing in
{% enddocs %}

{% docs historical_users_2fa__is_2fa_enabled %}
a flag that indiciates whether the user has 2fa enabled or not
{% enddocs %}

{% docs historical_users_2fa__is_90_day_active_user %}
a flag that indicates whether the user signed in within the last 90 days relative to the spine date
{% enddocs %}

{% docs historical_users_2fa__is_7_day_trusted_user_device %}
a flag that indicates whether the user had a trusted device within the last 7 days relative to the spine date
{% enddocs %}

{% docs historical_users_2fa__is_personal_email %}
a flag that indicates whether the email ends in a common email domain, it is flagged as a personal email
{% enddocs %}

{% docs historical_users_2fa__spine_date %}
a continuous series of dates used to ensure every date in the last 30 days 
{% enddocs %}

{% docs historical_users_2fa__is_backup_email_verified %}
boolean value that checks if the backup email was verified on that day, or any subsequent days until it was unverified
{% enddocs %}

{% docs historical_users_2fa__backup_updated_date %}
a date at which a backup email was either verified, or unverified
{% enddocs %}