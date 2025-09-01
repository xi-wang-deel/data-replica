{% docs stg_hofy_s3__saas_subscriptions__organization_id %}
Foreign key for the organization 
{% enddocs %}

{% docs stg_hofy_s3__saas_subscriptions__date_month %}
Calender month on which we determine whether the org was a subscriber or not
{% enddocs %}

{% docs stg_hofy_s3__saas_subscriptions__has_activated %}
Whether the organization activated in this month (started to be a saas subscriber)
{% enddocs %}

{% docs stg_hofy_s3__saas_subscriptions__has_churned %}
Whether the organization churned in this month (ceased to be a saas subscriber)
{% enddocs %}

{% docs stg_hofy_s3__saas_subscriptions__is_currently_churned %}
Whether the org was once a subscriber and is now churned
{% enddocs %}

{% docs stg_hofy_s3__saas_subscriptions__is_latest_date_month %}
Whether the date_month is the current month. Used in the visualisation layer.
{% enddocs %}

{% docs stg_hofy_s3__saas_subscriptions__organization_size %}
Organization size category using legacy hofy categories.
{% enddocs %}

{% docs stg_hofy_s3__saas_subscriptions__was_subscribed %}
Whether the organization was a subscriber in this month
{% enddocs %}

{% docs stg_hofy_s3__saas_subscriptions__was_subscribed_prior_month %}
Whether the organization was a subscriber in the month prior to this one, used to detect churn / activation events
{% enddocs %}

{% docs stg_hofy_s3__saas_subscriptions__latest_activation_date %}
The most recent date this organization became a subscriber
{% enddocs %}

{% docs stg_hofy_s3__saas_subscriptions__latest_churn_date %}
The most recent date this organization churned
{% enddocs %}
