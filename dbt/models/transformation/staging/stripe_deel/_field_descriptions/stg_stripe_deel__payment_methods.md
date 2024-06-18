# stg_stripe_deel__payment_methods

{% docs stg_stripe_deel__payment_methods__stripe_payment_method_id %}
Primary key
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__stripe_customer_id %}
Link to stripe customers table
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_address_city %}
Address billing details city
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_address_country %}
Address billing details country
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_address_line_1 %}
Address billing details line 1
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_address_line_2 %}
Address billing details line 2
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_address_postal_code %}
Address billing details postcode
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_address_state %}
Address billing details state
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_email %}
User email
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_name %}
User full name
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_phone %}
User phone number
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__type %}
'sepa_debit', 'bacs_debit', or 'card'
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__is_livemode %}
True/False, is transaction performed live (production)
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__created_at %}
Timestamp of creation for payment method
{% enddocs %}
