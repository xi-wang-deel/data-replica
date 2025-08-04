# int_sales_crediting_partner_hub

{% docs int_sales_crediting_partner_hub__uid %}
Unique identifier for the table. Unique to Account, Product, Partner Relationship Name and Revenue Month.
{% enddocs %}

{% docs int_sales_crediting_partner_hub__is_perpetuity_eligible %}
Indicates whether the partner is eligible to receive commission indefinitely (no time limit for crediting window).
{% enddocs %}

{% docs int_sales_crediting_partner_hub__partner_offer_amount %}
The percentage of revenue share offered to the partner for Revenue Share cases or the total offer value for non revenue-share cases.
{% enddocs %}

{% docs int_sales_crediting_partner_hub__revenue_month %}
Reporting month for the realized revenue
{% enddocs %}

{% docs int_sales_crediting_partner_hub__first_revenue_month %}
First month of revenue generated after the PRO is created in Salesforce
{% enddocs %}

{% docs int_sales_crediting_partner_hub__credited_mrr %}
Total MRR amount that can be credited to that partnership relation in the reporting month
{% enddocs %}

{% docs int_sales_crediting_partner_hub__revenue_type %}
Either `existing_product` or `cross_sell` depending on the revenue generation of that product for that account in question
{% enddocs %}

{% docs int_sales_crediting_partner_hub__partner_payout_amount %}
Total payout due to the partner. Revenue Share % * MRR or simply the offered value is it's not revenue share
{% enddocs %}
