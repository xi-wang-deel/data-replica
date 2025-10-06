{% docs stg_hofy_s3__revenue_records__contract_id %}
Foreign key for the contract against which this revenue is recognised. Null for revenue not associated with any contract.
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__invoice_entry_id %}
Foreign key for the I invoice entry against which this revenue was realised. For revenue records we get only from invoicing this is the primary key, but for revenue records where we have a revenue recognition record there are multiple rows per invoice entry because we recognise revenue daily.
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__invoice_id %}
Foreign key for the invoice containing the invoice entry against which this revenue was realised.
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__organization_id %}
Foreign key for customer organization
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__revenue_stream_id %}
Foreign key for the Deel revenue stream ID
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__arr_simple_gbp %}
ARR contribution from this record in GBP. Called simpled because it's 12x the revenue, whereas pre acquisition Hofy had a more complex way of computing ARR. 
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__arr_simple_usd %}
ARR contribution from this record in USD. Called simpled because it's 12x the revenue, whereas pre acquisition Hofy had a more complex way of computing ARR. 
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__company_size_segment %}
Company size segment in hofy pre-acquisition style
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__deel_customer_type %}
We track different types of deel customers. We have deel itself, then customers refered through Deel, customers who came through the deel API and customers who have nothing to do with deel at all.
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__end_user_country_code %}
Country code for the declared address of the user
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__end_user_state %}
US State for the declared address of the user. This is used in calculating US taxes for Hofy / Deel IT.
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__hofy_subsidiary_name %}
Name of the hofy subsidiary that is realising the revenue
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__invoice_entry_type %}
Type of revenue realised using the legacy hofy categories
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__is_deel %}
Whether this revenue is from deel. We filter this out when computing revenue post acqusition to avoid double counting.
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__new_revenue_type %}
Whether this revenue is withing the first 3 months of a customer organization placing their first order
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__organization_name %}
Name of the customer organization
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__reporting_month %}
Month in which the revenue is realised
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__revenue_gbp %}
Revenue from this record in GBP
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__revenue_stream_name %}
Name of the Deel revenue stream to which this revenue is assigned
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__revenue_usd %}
Revenue from this record in USD
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__source_table %}
Either revenue_recognition or invoice_entries. Tells us where we got the revenue record from.
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__cohort_start_date %}
For this customer organization, in what month did they place their first order. Used for producing cohort charts in the visualisation layer.
{% enddocs %}

{% docs stg_hofy_s3__revenue_records__reporting_date %}
Date on which the revenue was realised.
{% enddocs %}
