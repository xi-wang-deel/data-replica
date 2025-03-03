# stg_deel_public__withdraw_method

{% docs stg_deel_public__withdraw_method__withdraw_method_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__withdraw_method__profile_id %}
Foreign key. References public.profile.id
{% enddocs %}

{% docs stg_deel_public__withdraw_method__integration_id %}
Foreign key. References public.integrations.id
{% enddocs %}

{% docs stg_deel_public__withdraw_method__payment_method %}
Payment method
{% enddocs %}

{% docs stg_deel_public__withdraw_method__status %}
Status
{% enddocs %}

{% docs stg_deel_public__withdraw_method__is_default %}
Whether or not withdraw method is default
{% enddocs %}

{% docs stg_deel_public__withdraw_method___fivetran_deleted %}
Whether or not the record has been (hard) deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__withdraw_method__created_at %}
Timestamp when the withdraw method record was created
{% enddocs %}

{% docs stg_deel_public__withdraw_method__deleted_at %}
Timestamp when the withdraw method record was (soft) deleted
{% enddocs %}

{% docs stg_deel_public__withdraw_method___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__withdraw_method__payload %}
data related to specific method (email|iban|bank account)
{% enddocs %}