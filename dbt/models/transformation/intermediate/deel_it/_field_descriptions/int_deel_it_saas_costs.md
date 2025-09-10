# int_deel_it_saas_costs

{% docs int_deel_it_saas_costs__invoice_entry_id %}
Unique identifier for the invoice entry that contains SaaS services. Links to the source invoice entry record.
{% enddocs %}

{% docs int_deel_it_saas_costs__tcv_usd %}
Total Contract Value in USD for the SaaS service from the services TCV model. This represents the revenue booked for the SaaS service.
{% enddocs %}

{% docs int_deel_it_saas_costs__saas_cost_usd %}
Calculated SaaS cost in USD, calculated as 10% of the TCV (tcv_usd * 0.1). This represents the estimated cost of goods sold for delivering the SaaS service.
{% enddocs %}
