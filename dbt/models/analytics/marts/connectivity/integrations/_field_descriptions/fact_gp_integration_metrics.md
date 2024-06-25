
# fact_gp_integration_metrics

{% docs fact_gp_integration_metrics %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Integrations  
**Model description**: This table returns monthly GP integration revenue and GMV metrics for each organization.  
Note that this model includes only organizations with an active contract during the month and their associated revenue, hence, it doesn't include the entire revenue of GP.
{% enddocs %}

{% docs fact_gp_integration_metrics__revenue_usd %}
The revenue of Global Payroll.  
Organization-level revenue recording began in September 2023 and was automated in December 2023.
{% enddocs %}

{% docs fact_gp_integration_metrics__gmv_usd %}
The GMV of Global Payroll associated with paid and processing invoices.
{% enddocs %}

{% docs fact_gp_integration_metrics__integration_names %}
The name of GP/HRIS integrations comma separated.
{% enddocs %}

{% docs fact_gp_integration_metrics__has_gp_integration_activated %}
Boolean if the organization has a GP integration activated.
{% enddocs %}
