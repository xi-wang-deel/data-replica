{% docs fact_activation_revenue_contributors__revenue_activation_key %}
Surrogate key using date_month, contract_id and revenue stream id as to have a primary key avoiding duplicates
{% enddocs %}

{% docs fact_activation_revenue_contributors__revenue_month %}
Month of revenue contribution based on the revenue date 
{% enddocs %}

{% docs fact_activation_revenue_contributors__contract_id %}
Contract ID for a given revenue
{% enddocs %}

{% docs fact_activation_revenue_contributors__revenue_stream_id %}
Revenue stream ID based on the fact_revenues
{% enddocs %}

{% docs fact_activation_revenue_contributors__is_activated %}
is_activated flag. It will be true once the last month we didn't find any revenue for this contract id
{% enddocs %}

{% docs fact_activation_revenue_contributors__is_deactivated %}
is_deactivated flag. It will be true once the next month we didn't find any revenue for this contract id
{% enddocs %}

{% docs fact_activation_revenue_contributors__is_revenue_contributor %}
Boolean field checking if the contract is revneue contributor in a given month
{% enddocs %}

