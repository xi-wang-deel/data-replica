# deel_mobility_retention.sql

{% docs contract_first_month %}
Month the contract has its first SaaS revenue, it marks the initiation of a cohort
{% enddocs %}

{% docs analysed_month %}
Month in which the churn is assessed
{% enddocs %}

{% docs is_mobility %}
Classifier to check if a contract has ever had any mobility product team revenue
{% enddocs %}

{% docs number_contracts %}
How many contracts were created in that first_contract_month
{% enddocs %}

{% docs number_months %}
Number months between the contract first month and the analysed month
{% enddocs %}

{% docs number_active_contracts %}
How many contracts are still active at the end of the analysed month
{% enddocs %}

{% docs active_percentage %}
Out of all the contracts that were created in that contract_created_month, how many are still active in this analysed month
{% enddocs %}
