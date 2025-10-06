# stg_payspace_s3__customer_stats

{% docs stg_payspace_s3__customer_stats__unique_key %}
Unique key for each row in the table
{% enddocs %}

{% docs stg_payspace_s3__customer_stats__payspace_organization_id %}
Org ID for the Payspace Company Group ID field
{% enddocs %}

{% docs stg_payspace_s3__customer_stats__payspace_entity_id %}
Entity ID for the Payspace Company ID field
{% enddocs %}

{% docs stg_payspace_s3__customer_stats__payspace_entity_name %}
Name of the Payspace customer entity
{% enddocs %}

{% docs stg_payspace_s3__customer_stats__revenue_type %}
Categorical field indicating what kind of revenue the row is classified as. 4 possible options: Recurring, Once Off, Periodic, -.
{% enddocs %}

{% docs stg_payspace_s3__customer_stats__country %}
Long-form country name of the Payspace customer entity being billed
{% enddocs %}

{% docs stg_payspace_s3__customer_stats__alpha_3_country_code %}
3-letter alpha code for the country name of the Payspace customer entity being billed
{% enddocs %}

{% docs stg_payspace_s3__customer_stats__billing_currency %}
Currency for the amount field
{% enddocs %}

{% docs stg_payspace_s3__customer_stats__agency %}
the name of the business partner or direct customer group associated with the company being billed.
{% enddocs %}

{% docs stg_payspace_s3__customer_stats__is_managed_payspace %}
Boolean indicating whether it's a Managed Payspace customer
{% enddocs %}

{% docs stg_payspace_s3__customer_stats__is_active %}
Boolean indicating whether it's an active customer
{% enddocs %}

{% docs stg_payspace_s3__customer_stats__employees_active %}
The number of employees billed from that entity in a given month
{% enddocs %}

{% docs stg_payspace_s3__customer_stats__amount_local %}
Local amount of the revenue record
{% enddocs %}

{% docs stg_payspace_s3__customer_stats__transaction_month %}
Month of record
{% enddocs %}
