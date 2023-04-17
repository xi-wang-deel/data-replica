{% docs revops_monthly_product_metrics_id %}
Surrogate key to create a unique id for all values
{% enddocs %}

{% docs revops_monthly_product_metrics__analysed_month %}
Month from fact_organization_activity.
{% enddocs %}

{% docs revops_monthly_product_metrics__organization_id %}
Organization ID coming from fact_organization_activity.
{% enddocs %}

{% docs revops_monthly_product_metrics__account_id %}
Salesforce account_id from the organization.
{% enddocs %}

{% docs revops_monthly_product_metrics__revenue_category %}
EOR, IC, Shield or Premium (more products will be added in the future).
{% enddocs %}

{% docs revops_monthly_product_metrics__new_active_contracts %}
Total number of contracts, signed by both the client and contractor/employee, in progress in their first month.
{% enddocs %}

{% docs revops_monthly_product_metrics__total_active_contracts %}
Total number of contracts, signed by both the client and contractor/employee, in progress in the platform.
{% enddocs %}

{% docs revops_monthly_product_metrics__renewing_active_contracts %}
Total number of contracts, signed by both the client and contractor/employee, in progress in the platform that are not in their first month.
{% enddocs %}

{% docs revops_monthly_product_metrics__total_payable_contracts %}
Total number of contracts with paid/issued invoices in a given month paid by the client (minimum at processing stage).
{% enddocs %}

{% docs revops_monthly_product_metrics__revenue_usd %}
Revenue from the organization on this revenue category and this period.
{% enddocs %}
