# stg_deel_public__users

{% docs stg_deel_public__users__user_id %}
The id associated with a user's account which can contain more than a user profile id associated with it. This is only used in the back-end of the app
{% enddocs %}

{% docs stg_deel_public__users__user_uuid %}
System public id
{% enddocs %}

{% docs stg_deel_public__users__email %}
email as typed by the user
{% enddocs %}

{% docs stg_deel_public__users__password_digest %}
hashed password
{% enddocs %}

{% docs stg_deel_public__users__salt %}
password random salt
{% enddocs %}

{% docs stg_deel_public__users__firebase %}
DEPRECATED
{% enddocs %}

{% docs stg_deel_public__users__normalized_email %}
normalized email address, lowercase
{% enddocs %}

{% docs stg_deel_public__users__source %}
How did you hear about us data
{% enddocs %}

{% docs stg_deel_public__users__other_source_input %}
Free-text input for the signup source if another option was selected. Originally from the othersource column.
{% enddocs %}

{% docs stg_deel_public__users__ip %}
IP during registration
{% enddocs %}

{% docs stg_deel_public__users__user_agent %}
userAgent registration
{% enddocs %}

{% docs stg_deel_public__users__finger_print %}
Browser fingerprint
{% enddocs %}

{% docs stg_deel_public__users__totp_secret %}
2fa secret
{% enddocs %}

{% docs stg_deel_public__users__affiliate %}
Identifier for any affiliate program the user signed up through from the source system.
{% enddocs %}

{% docs stg_deel_public__users__reason_blocked %}
What the user was blocked for
{% enddocs %}

{% docs stg_deel_public__users__blocked_comment %}
the comment for the user latest block
{% enddocs %}

{% docs stg_deel_public__users__lastlogindata %}
A JSON object containing timestamps for the last login event for each authentication method.
{% enddocs %}

{% docs stg_deel_public__users__backup_email %}
Backup email for account access
{% enddocs %}

{% docs stg_deel_public__users__other_source %}
Additional free-text field for the signup source from the source system. Mapped from the othersource column.
{% enddocs %}

{% docs stg_deel_public__users__preferred_language %}
Language code for the localization
{% enddocs %}

{% docs stg_deel_public__users__can_fallback_to_email_otp %}
whether the user can fallback to email otp
{% enddocs %}

{% docs stg_deel_public__users__is_blocked %}
when true - this account will be blocked until further investigation
{% enddocs %}

{% docs stg_deel_public__users__is_backup_email_verified %}
Is backup email succesfully verified
{% enddocs %}

{% docs stg_deel_public__users__totp_retry %}
A counter for TOTP retry attempts from the source system.
{% enddocs %}

{% docs stg_deel_public__users__attempts %}
number of invalid attempts
{% enddocs %}

{% docs stg_deel_public__users__created_at %}
Timestamp of when the user account was created in the source system.
{% enddocs %}

{% docs stg_deel_public__users__updated_at %}
Timestamp of the last update to the user record in the source system.
{% enddocs %}

{% docs stg_deel_public__users__verified_at %}
when was this email address verified
{% enddocs %}

{% docs stg_deel_public__users__logged_out_at %}
when did user logged out last time
{% enddocs %}

{% docs stg_deel_public__users__resetted_at %}
when did user asked to reset his password
{% enddocs %}

{% docs stg_deel_public__users__password_changed_at %}
when did the user change their password
{% enddocs %}

{% docs stg_deel_public__users__backup_email_verified_at %}
When was backup email verified
{% enddocs %}