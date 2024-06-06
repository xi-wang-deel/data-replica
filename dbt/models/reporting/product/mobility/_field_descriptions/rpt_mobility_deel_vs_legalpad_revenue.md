# rpt_mobility_deel_vs_legalpad_revenue.sql

{% docs deel_vs_legalpad_revenue__transaction_id %}
Unique identifier for the transaction, for deel revenue streams it is the contract id, for Legalpad is the opportunity id
{% enddocs %}

{% docs deel_vs_legalpad_revenue__stage_name %}
For Deel accounted revenue is just closed won, for Legalpad is the stage of the opportunity
{% enddocs %}

{% docs deel_vs_legalpad_revenue__revenue_stream %}
For Deel accounted revenue is the revenue stream, either Legalpad or mobility, for Legalpad is just Legalpad
{% enddocs %}

{% docs deel_vs_legalpad_revenue__accounting_type %}
Differentiator for Deel vs Legalpad
{% enddocs %}

{% docs deel_vs_legalpad_revenue__sales_revenue_date %}
For Deel, it is the date the revenue is accrued, for Legalpad the date the opportunity entered the stage
{% enddocs %}

{% docs deel_vs_legalpad_revenue__revenue_in_usd %}
Amount of revenue accrued in USD
{% enddocs %}
