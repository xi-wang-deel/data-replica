# stg_deel_public__payment_methods

{% docs stg_deel_public__payment_methods__method_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__payment_methods__profile_id %}
References public.profile.id
{% enddocs %}

{% docs stg_deel_public__payment_methods__organization_id %}
References public.organizations.id
{% enddocs %}

{% docs stg_deel_public__payment_methods__verify_attempts %}
verification attempts on ach
{% enddocs %}

{% docs stg_deel_public__payment_methods__payment_method %}
type of payment method
{% enddocs %}

{% docs stg_deel_public__payment_methods__payment_method_type %}
type of payment method, encapsulated between push and pull
{% enddocs %}

{% docs stg_deel_public__payment_methods__verification_status %}
Verification status
{% enddocs %}

{% docs stg_deel_public__payment_methods__is_active %}
true when this method is enabled
{% enddocs %}

{% docs stg_deel_public__payment_methods__is_default %}
Whether or not method is default
{% enddocs %}

{% docs stg_deel_public__payment_methods__is_cross_border %}
if the payment method is a cross border method
{% enddocs %}

{% docs stg_deel_public__payment_methods__issuer_country_code %}
Payment method issuer country code (e.g. AU, ES, US)
{% enddocs %}

{% docs stg_deel_public__payment_methods__card_brand %}
Card brand (e.g. visa, mastercard)
{% enddocs %}

{% docs stg_deel_public__payment_methods__card_funding_type %}
Type of card funding: credit, debit, or prepaid
{% enddocs %}

{% docs stg_deel_public__payment_methods__payload %}
`SENSITIVE` extra data for this method, required when using 3rd party service to pay/withdraw
{% enddocs %}

{% docs stg_deel_public__payment_methods__refreshed_at %}
last time the method payload was refreshed
{% enddocs %}

{% docs stg_deel_public__payment_methods__created_at %}
Timestamp when the method record was created
{% enddocs %}

{% docs stg_deel_public__payment_methods__updated_at %}
Timestamp when the method record was last updated
{% enddocs %}

{% docs stg_deel_public__payment_methods__deleted_at %}
Timestamp when the method record was (soft) deleted
{% enddocs %}

{% docs stg_deel_public__payment_methods___fivetran_deleted %}
Whether or not the method record is deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__payment_methods___fivetran_synced %}
Timestamp when the method record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__payment_methods__issuer_currency %}
Issuer currency extraxcted from payload metadata 
{% enddocs %}



