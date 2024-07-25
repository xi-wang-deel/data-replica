
# int_salesforce_opportunity_revenue

{% docs int_salesforce_opportunity_revenue__opportunity_revenue_usd %}
Revenue attributed to the opportunity, based on fact_revenues. Note that that table is on organization level only, so
we estimate a share for the opportunities under each organization based on total_price in Opportunity Line Items. 
{% enddocs %}
