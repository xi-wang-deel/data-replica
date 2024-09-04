# rpt_fintech_revenue_monthly_org_contract

{% docs rpt_fintech_revenue_monthly_org_contract__organization_id %}
Related id to organization table
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__account_type %}
Categorization of account, eg:
- Prospect
- Customer
- Partner
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__contract_aggregation %}
EOR, GP or IC. Logic from revenue looker dashboard
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__fx_gmv_usd %}
Sum of child invoice amount where the currency <> gmv_currency
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__fx_payin_spread_usd %}
Revenue stream id 16 realized by deel, in USD (converted at the moment the payin is processed by Deel)
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__gmv_usd %}
Sum of invoice amount, in USD
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__hypothetical_gmv_usd %}
Reference month GMV, if it had the same FX GMV and FX spread as the previous month
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__fx_impact_fx_gmv_ratio_usd %}
Impact on revenue if the reference month had previous month "FX GMV / GMV"
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__fx_impact_gmv_usd %}
Impact on revenue if the reference month had previous month GMV
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__fx_impact_revenue_fx_ratio_usd %}
Impact on revenue if the reference month had previous month "FX GMV / FX Spread revenue"
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__is_churn %}
True/False - if the the last payment for this organization was made more than 2 month ago then it is considered churned
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__join_type %}
ref + revious, only previous month or only ref month.
Checks if unique key exists in the reference month and previous month
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__max_churn_month %}
Month that most recent churn event was recorded. This does not include the current incomplete month.
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__month %}
Month of reference
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__previous_fx_gmv_usd %}
Previous month FX GMV, in USD
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__previous_fx_payin_spread_usd %}
Previous month FX pay-in spread, in USD
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__previous_gmv_usd %}
Previous month GMV, in USD
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__previous_month %}
Previous month
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__previous_ratio_fx_gmv_usd %}
Previous month "FX GMV / GMV"
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__previous_ratio_fx_revenue_fx_gmv_usd %}
Previous month "FX GMV / FX Spread revenue"
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__ratio_fx_gmv_usd %}
Reference month "GMV / FX GMV""
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__ratio_fx_revenue_fx_gmv_usd %}
Reference month "FX GMV / FX Spread revenue"
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__fx_residual_usd %}
Difference due of "revenue_diff + impact_gmv + impact_fx_gmv_ratio + impact_revenue_fx_ratio"
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__fx_revenue_diff_usd %}
FX spread revenue MoM difference
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__revenue_type %}
Checks if FX spread revenue comes from a New Org or Churn 
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__unique_key %}
PK
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__first_due_date %}
First due date of the invoice
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__first_payment_date %}
Date of the first paid invoice per organization (only consider type PAYMENT)           
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_org_contract__last_saas_revenue_date %}
Most recent timestamp of SaaS revenue recorded in the revenue tables.
* Notes:
  * This only includes values where revenue is attributed to a contract ID.
  * This only includes revenue streams where is_saas = true.
{% enddocs %}
