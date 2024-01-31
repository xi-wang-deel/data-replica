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


# stg_deel_client_payments__payment_statement_fx_fees_comparisons

{% docs stg_deel_client_payments__payment_statement_fx_fees_comparisons__comparison_id %}
Primary key
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_fx_fees_comparisons__invoice_id %}
Reference to payment statement which use this fx fees
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_fx_fees_comparisons__fx_config_key %}
Type of Fx Fees used for the payment statement currency exchange
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_fx_fees_comparisons__standard_exchange_fee %}
Exchange fee we would charge if dynamic fx fees were not used
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_fx_fees_comparisons__fx_fees_standard %}
Standard fx fees for the payment statement currency exchange that we would use instead of dynamic fx fees
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_fx_fees_comparisons__created_at %}
Registry creation date
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_fx_fees_comparisons__updated_at %}
Registry update date
{% enddocs %}
        
