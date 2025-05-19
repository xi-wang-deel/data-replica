# rpt_ic_milestones_payouts_forecast

{% docs rpt_ic_milestones_payouts_forecast__ic_milestones_forecast_id %}
A unique surrogate key for each row in the table, representing an organization's milestone contract payout forecast for a specific month. Generated from the combination of analysed_month and organization_id.
{% enddocs %}

{% docs rpt_ic_milestones_payouts_forecast__analysed_month %}
The month for which the contract payouts and forecast are being analyzed. This is the primary time dimension for the report.
{% enddocs %}

{% docs rpt_ic_milestones_payouts_forecast__organization_id %}
The unique identifier for the client organization whose contracts are being analyzed.
{% enddocs %}

{% docs rpt_ic_milestones_payouts_forecast__count_ic_milestones_contracts %}
The distinct count of active 'payg_milestones' contracts for the organization in the analysed_month. This reflects contracts that meet activity criteria (e.g., recent payment, tenure).
{% enddocs %}

{% docs rpt_ic_milestones_payouts_forecast__sum_ic_milestones_gross_pay_predict_usd %}
The sum of predicted gross pay in USD for all active 'payg_milestones' contracts for the organization in the analysed_month. The prediction is typically based on a 3-month rolling average of past payments for each contract.
{% enddocs %}

{% docs rpt_ic_milestones_payouts_forecast__sum_ic_milestones_gross_pay_actual_usd %}
The sum of actual gross pay in USD for 'payg_milestones' contracts for the organization, related to the analysed_month. Depending on the data lag and join logic (e.g., if `total_sum_amount_usd` comes from `analysed_month + 1 month` payments), this might represent payments for the month following the `analysed_month`.
{% enddocs %}
