{% docs stg_hofy_s3__reporting_date %}
The calendar reporting date for Hofy's revenue and ARR. This is computed daily for products and services for which we have a daily revenue recognition process, and monthly for products and services where we only recognise the revenue at point of invoice.
{% enddocs %}

{% docs stg_hofy_s3__unique_key %}
Unique key for Hofy revenue data load on organization, revenue stream and date.
{% enddocs %}

{% docs stg_hofy_s3__type %}
Revenue type fixed as string value 'it' for compatibility in int_revenue_union.
{% enddocs %}

{% docs stg_hofy_s3__currency %}
Imported Hofy revenue currency string fixed as string value 'USD' as currency conversion is done in the Hofy DBT pipeline.
{% enddocs %}

{% docs stg_hofy_s3__fx_rate %}
FX rate for imported hofy revenue to USD, fixed as 1 as currency conversion done in Hofy DBT pipeline.
{% enddocs %}
