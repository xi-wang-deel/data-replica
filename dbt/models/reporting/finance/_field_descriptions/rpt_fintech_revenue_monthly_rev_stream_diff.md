# rpt_fintech_revenue_monthly_rev_stream_diff

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__fx_impact_fx_gmv_ratio_usd %}
USD impact in the pay-in FX spread revenue due to the difference in invoice FX GMV   
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__fx_impact_gmv_usd %}
USD impact in the pay-in FX spread revenue due to the difference in invoice GMV
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__fx_impact_revenue_fx_ratio_usd %}
USD impact in the pay-in FX spread revenue due to the difference in FX spread ratio
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__fx_residual_usd %}
The FX impact is calculated using the proportion of GMV, FX GMV and FX Spread. 
This calculation will not match 100% of the difference, the residual is this difference.
In the future we might use the proportion to force the calculation to result in the same amount,
but first we'll validate the numbers and check if everything is consistent
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__hypothetical_gmv_usd %}
Is the GMV this month would have had if it had the same ratios as last month (previous_ratio_fx_gmv_usd * previous_ratio_fx_revenue_fx_gmv_usd,)
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__impact_fx_spread_usd %}
The difference between the reference month FX spread revenue and the previous month FX spread revenue
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__impact_late_payment_fee_usd %}
The difference between the reference month late payment fee revenue and the previous month late payment fee revenue
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__impact_not_paid_invoices_usd %}
The difference between the reference not paid invoices revenue and the previous month not paid invoices revenue
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__impact_provider_fixed_usd %}
The difference between the reference provider fixed revenue and the previous month provider fixed revenue
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__impact_provider_variable_usd %}
The difference between the reference provider variable revenue and the previous month provider variable revenue
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__impact_refund_usd %}
The difference between the reference refund invoices revenue and the previous month refund invoices revenue
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__previous_fintech_revenue_usd %}
Previous month fintech revenue in USD, revenue_category = 'Fintech invoice'
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__previous_fx_gmv_usd %}
Previous month FX GMV in USD
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__previous_fx_spread_usd %}
Previous month FX spread (%)
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__previous_late_payment_fee_usd %}
Previous month Late payment fee in USD
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__previous_month %}
Reference month - 1 month.
(e.g. if reference month: 2024-06; previous month will be 2024-05)
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__previous_not_paid_invoices_usd %}
Previous month not paid invoices revenue in USD
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__previous_gmv_usd %}
Previous month GMV (sum of invoice payment amount in USD)
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__previous_provider_fixed_usd %}
Previous month provider fixed revenue usd
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__previous_provider_variable_usd %}
Previous month provider variable revenue usd
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__previous_ratio_fx_gmv_usd %}
Previous month ratio between GMV and FX GMV
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__previous_ratio_fx_revenue_fx_gmv_usd %}
Previous month ratio between FX GMV and FX revenue
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__previous_refund_usd %}
Previous month refund invoices revenue
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__fintech_revenue_usd %}
Reference month fintech revenue in USD, revenue_category = 'Fintech invoice'
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__fx_gmv_usd %}
Reference month FX GMV USD
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__fx_spread_usd %}
Reference month FX spread revenue
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__gmv_usd %}
Reference month invoice GMV
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__late_payment_fee_usd %}
Reference month late payment fee revenue
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__month %}
Reference month
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__not_paid_invoices_usd %}
Reference month not paid invoices revenue
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__provider_fixed_usd %}
Reference month provider fixed revenue
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__provider_variable_usd %}
Reference month provider variable revenue
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__ratio_fx_gmv_usd %}
Reference month ratio between GMV and FX GMV
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__ratio_fx_revenue_fx_gmv_usd %}
Reference month ratio between FX GMV and FX revenue
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__refund_usd %}
Reference month invoice refund revenue
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__rev_stream_residual_usd %}
Difference between the fintech revenue and the revenue streams
{% enddocs %}

{% docs rpt_fintech_revenue_monthly_rev_stream_diff__revenue_diff_usd %}
Difference of the reference month and last month fintech revenue in USD
{% enddocs %}
