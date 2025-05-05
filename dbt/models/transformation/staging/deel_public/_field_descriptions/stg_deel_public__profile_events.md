# stg_deel_public__profile_events

{% docs stg_deel_public__profile_events__actor_id %}
Link to user table of who made the change
{% enddocs %}

{% docs stg_deel_public__profile_events__payment_transaction_id %}
References payments.transaction.id
{% enddocs %}

{% docs stg_deel_public__profile_events__profile_event_id %}
profile event id
{% enddocs %}

{% docs stg_deel_public__profile_events__profile_id %}
Link to profile table 
{% enddocs %}

{% docs stg_deel_public__profile_events__transaction_id %}
References public.transaction.id
{% enddocs %}

{% docs stg_deel_public__profile_events__withdrawal_id %}
References public.withdrawal.id
{% enddocs %}

{% docs stg_deel_public__profile_events__invoice_id %}
References public.invoice.id
{% enddocs %}

{% docs stg_deel_public__profile_events__actor_type %}
'AdminAgent' (admin) or 'Profile' (external)
{% enddocs %}

{% docs stg_deel_public__profile_events__current_step %}
current step of profile event 
{% enddocs %}

{% docs stg_deel_public__profile_events__new_event_value %}
new event value derived from payload; present
{% enddocs %}

{% docs stg_deel_public__profile_events__payload %}
event payload
{% enddocs %}

{% docs stg_deel_public__profile_events__previous_event_value %}
event value derived from payload; present
{% enddocs %}

{% docs stg_deel_public__profile_events__type %}
Type of the change
{% enddocs %}

{% docs stg_deel_public__profile_events__platform %}
only for logins, did the user log in using the app or web
{% enddocs %}

{% docs stg_deel_public__profile_events__device_screen_height %}
what is the height of the device the user logged in with
{% enddocs %}

{% docs stg_deel_public__profile_events__device_screen_width %}
what is the width of the device the user logged in with
{% enddocs %}

{% docs stg_deel_public__profile_events__created_at %}
created at timestamp
{% enddocs %}

{% docs stg_deel_public__profile_events__deleted_at %}
deleted at timestamp
{% enddocs %}

{% docs stg_deel_public__profile_events__updated_at %}
updated at timestamp
{% enddocs %}

{% docs stg_deel_public__profile_events___fivetran_deleted %}
fivetran deleted timestamp
{% enddocs %}

{% docs stg_deel_public__profile_events___fivetran_synced %}
fivetran synced timestamp
{% enddocs %}

{% docs stg_deel_public__profile_events__is_using_2fa %}
Indicates whether 2FA was used during login.
{% enddocs %}

{% docs stg_deel_public__profile_events__otp_provider %}
Indicates method used to deliver the one-time password (OTP) for login verification.
{% enddocs %}

{% docs stg_deel_public__profile_events__grant_type %}
Indicates method used to complete the login (Google, QR, Mobile App, etc.).
{% enddocs %}