# rpt_fintech_revenue_monthly_rev_shift

{% docs rpt_fintech_revenue_monthly_rev_shift__organization_id %}
The id of each organization in the Deel platform
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_shift__amount_usd %}
amount of the invoice pay-in in USD
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_shift__contract_aggregation %}
Definition from revenue: EOR, IC, GP or Others
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_shift__month_diff_type %}
Define if the invoice was paid and if it had revenue shift  
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_shift__fx_payin_spread_usd %}
Revenue stream id 16 realized by deel, in USD (converted at the moment the payin is processed by Deel)
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_shift__month %}
Invoice issued_at or paid_at, depending on type dimension (issued or paid) 
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_shift__organization_revenue_type %}
Churn, new org or normal
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_shift__revenue_shift_subtype %}
More granularity when invoice is revenue shift: Revenue shift 1 month, Revenue shift more than 1 month, Revenue shift paid before issue date
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_shift__revenue_shift_type %}
Issued and paid in current month, Revenue shift or Not paid invoice
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_shift__type %}
"Type of the organization. Currently we have individual, company or null"
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_shift__unique_key %}
PK
{% enddocs %}
