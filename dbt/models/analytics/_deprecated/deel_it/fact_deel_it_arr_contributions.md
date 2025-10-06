{% docs fact_deel_it_arr_contributions__hofy_organization_id %}
"Hofy's internal platform identifier for a customer organization. These are incrementing integers. We have an organization entry for every organization that has ever had an account, including those who do trials and then churn. One organization can have multiple subsidiaries which we refer to in our data model as billing entities."
{% enddocs %}

{% docs fact_deel_it_arr_contributions__revenue_stream_id %}
"Identifier of a revenue stream. This is the primary key of this table"
{% enddocs %}

{% docs fact_deel_it_arr_contributions__arr_gbp %}
"Annualised Run Rate in GBP computed at a daily aggregation based on the rolling monthly sum of the revenue records"
{% enddocs %}

{% docs fact_deel_it_arr_contributions__arr_type %}
"Top level ARR type - rental, purchase, invoiced or addon"
{% enddocs %}

{% docs fact_deel_it_arr_contributions__arr_usd %}
"Annualised Run Rate in USD computed at a daily aggregation based on the rolling monthly sum of the revenue records"
{% enddocs %}

{% docs fact_deel_it_arr_contributions__company_size_segment %}
"Hofys internal banding for customer size segments, included here so we can reconcile reports back to Hofys existing BI reports."
{% enddocs %}

{% docs fact_deel_it_arr_contributions__date_day %}
"The date on which we compute the ARR by taking the rolling monthly sum of the revenue records"
{% enddocs %}

{% docs fact_deel_it_arr_contributions__is_last_day_of_month %}
"Whether this date is the last day of the month. Use in the visualisation layer to get a view of monthly ARR by just showing the last day of each month"
{% enddocs %}

{% docs fact_deel_it_arr_contributions__new_revenue_type %}
"New revenue type describes how this revenue streams works. The values are: 
- Payment Processing
- Services
- SaaS Subscription
- FX
- Revenue Share
- Client funds Interests
- Other"
{% enddocs %}

{% docs fact_deel_it_arr_contributions__organization_name %}
"Display name of the overarching customer organization."
{% enddocs %}

{% docs fact_deel_it_arr_contributions__revenue_stream_name %}
"The name for the revenue stream as owned by the finance team"
{% enddocs %}

{% docs fact_deel_it_arr_contributions__cohort_start_date %}
"For the organization in question, in which month did they place their first order. Used for cohorting ARR contributions"
{% enddocs %}

