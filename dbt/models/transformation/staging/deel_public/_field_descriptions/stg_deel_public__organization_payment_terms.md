# stg_deel_public__organization_payment_terms

{% docs stg_deel_public__organization_payment_terms__organization_payment_terms_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__organization_payment_terms__organization_id %}
References public.organizations
{% enddocs %}

{% docs stg_deel_public__organization_payment_terms__netx_description %}
Description of the payment terms, example Net 30, Net 15
{% enddocs %}

{% docs stg_deel_public__organization_payment_terms__netx_type %}
To indicate the type of payment terms set, where N/A means no payment terms set
{% enddocs %}

{% docs stg_deel_public__organization_payment_terms__netx_status %}
To indicate when a status if the payment term config is current or if it was changed
e.g. ACTIVE, OUTDATED
{% enddocs %}

{% docs stg_deel_public__organization_payment_terms__netx_days_until_payment_due %}
To indicate total days until a client payment becomes due.
example, having 15 days as a value, means that a client payment will be processed early and the client has 15 days to send the money to Deel
{% enddocs %}

{% docs stg_deel_public__organization_payment_terms__created_at %}
Timestamp when the organization payment terms record was created
{% enddocs %}

{% docs stg_deel_public__organization_payment_terms__updated_at %}
Timestamp when the organization payment terms record was last updated
{% enddocs %}

{% docs stg_deel_public__organization_payment_terms__netx_fee %}
Fee (percentage) of the applied payment term.
{% enddocs %}
