# stg_deel_client_payments__client_payment_settings

{% docs stg_deel_client_payments__client_payment_settings__client_payment_settings_id %}
Primary key
{% enddocs %}

{% docs stg_deel_client_payments__client_payment_settings__client_payment_settings_uuid %}
client payment settings public id
{% enddocs %}

{% docs stg_deel_client_payments__client_payment_settings__organization_uuid %}
References public.organizations.public_id
{% enddocs %}

{% docs stg_deel_client_payments__client_payment_settings__late_payment_fee %}
Late payment fee percent, from the "Customized Fees" section in Admin. 
This is the percent we charge every day for a late payment.
Data is only populated for clients where the late payment fee is different than the "standard"/default fee that Deel charges. 
{% enddocs %}

{% docs stg_deel_client_payments__client_payment_settings__created_at %}
Timestamp when the client payment settings record was created
{% enddocs %}

{% docs stg_deel_client_payments__client_payment_settings__updated_at %}
Timestamp when the client payment settings record was last updated
{% enddocs %}
