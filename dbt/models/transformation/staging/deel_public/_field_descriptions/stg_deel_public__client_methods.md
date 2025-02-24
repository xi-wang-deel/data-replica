# stg_deel_public__client_methods

{% docs stg_deel_public__client_methods__client_method_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__client_methods__profile_id %}
Foreign key. References public.profile.id
{% enddocs %}

{% docs stg_deel_public__client_methods__payment_method %}
Payment method
{% enddocs %}

{% docs stg_deel_public__client_methods__bank_details_name %}
Bank details: name
{% enddocs %}

{% docs stg_deel_public__client_methods__bank_details_email %}
Bank details: email
{% enddocs %}

{% docs stg_deel_public__client_methods__bank_details_currency %}
Bank details: currency
{% enddocs %}

{% docs stg_deel_public__client_methods__bank_details_legal_type %}
Bank details: legal type
{% enddocs %}

{% docs stg_deel_public__client_methods__bank_details_account_number %}
Bank details: account number
{% enddocs %}

{% docs stg_deel_public__client_methods__is_default %}
true when this is the default client method
{% enddocs %}

{% docs stg_deel_public__client_methods___fivetran_deleted %}
Whether or not this record is (hard) deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__client_methods__created_at %}
Timestamp the client method record was created
{% enddocs %}

{% docs stg_deel_public__client_methods__updated_at %}
Timestamp the client method record was last updated
{% enddocs %}

{% docs stg_deel_public__client_methods__deleted_at %}
Timestamp the client method record was (soft) deleted
{% enddocs %}

{% docs stg_deel_public__client_methods___fivetran_synced %}
Timestamp the record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__client_methods__payload %}
data related to specific method (email|iban|bank account)
{% enddocs %}

{% docs stg_deel_public__client_methods__payments_method_uuid %}
Unique identifier for the payment method
{% enddocs %}

{% docs stg_deel_public__client_methods__organization_id %}
Foreign key. References the organization this client method belongs to
{% enddocs %}