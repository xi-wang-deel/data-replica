# stg_stripe_sorted__plan

{% docs stripe_sorted__plan_plan_id %}
The primary key for the Plan table in Stripe. 
{% enddocs %}

{% docs stripe_sorted__plan_product_id %}
The id of the product whose pricing this plan determines.
{% enddocs %}

{% docs stripe_sorted__plan_aggregate_usage %}
Specifies a usage aggregation strategy for prices of usage_type=metered. 
Allowed values are sum for summing up all usage during a period, last_during_period for using the last usage record reported within a period,
last_ever for using the last usage record ever (across period bounds) or max which uses the usage record with the maximum reported usage during a period. Defaults to sum. 
In the plan source table as aggregate_usage.
{% enddocs %}

{% docs stripe_sorted__plan_billing_scheme %}
Describes how to compute the price per period.
{% enddocs %}

{% docs stripe_sorted__plan_currency %}
Three-letter ISO currency code, in lowercase.
{% enddocs %}

{% docs stripe_sorted__plan_interval %}
The number of intervals between subscription billings. For example, interval_count=3 bills every 3 months. In the plan source table as interval_count.
{% enddocs %}

{% docs stripe_sorted__plan_nickname %}
 A brief description of the plan, hidden from customers.
{% enddocs %}

{% docs stripe_sorted__plan_active %}
Whether the plan can be used for new purchases.
{% enddocs %}

{% docs stripe_sorted__plan_created_at %}
 Time at which the object was created. Measured in seconds since the Unix epoch.
{% enddocs %}
