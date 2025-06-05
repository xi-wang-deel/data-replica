{% docs stg_hofy_s3__arr_contributions__arr_gbp %}
Annualised Run Rate in GBP computed at a daily aggregation based on the rolling monthly sum of the revenue records
{% enddocs %}

{% docs stg_hofy_s3__arr_contributions__arr_type %}
Top level ARR type - rental, purchase, invoiced or addon
{% enddocs %}

{% docs stg_hofy_s3__arr_contributions__arr_usd %}
Annualised Run Rate in USD computed at a daily aggregation based on the rolling monthly sum of the revenue records
{% enddocs %}

{% docs stg_hofy_s3__arr_contributions__date_day %}
The date on which we compute the ARR by taking the rolling monthly sum of the revenue records
{% enddocs %}

{% docs stg_hofy_s3__arr_contributions__is_last_day_of_month %}
Whether this date is the last day of the month. Use in the visualisation layer to get a view of monthly ARR by just showing the last day of each month
{% enddocs %}

{% docs stg_hofy_s3__arr_contributions__cohort_start_date %}
For the organization in question, in which month did they place their first order. Used for cohorting ARR contributions
{% enddocs %}

{% docs stg_hofy_s3__arr_contributions__revenue_stream_name %}
The name for the revenue stream as owned by the finance team
{% enddocs %}
