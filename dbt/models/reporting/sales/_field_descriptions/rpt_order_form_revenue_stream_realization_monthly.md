# rpt_order_form_revenue_stream_realization_monthly


{% docs rpt_order_form_revenue_stream_realization_monthly__unique_key %}
Unique key generated from reporting_month, organization_id, business_unit, primary_product_code, and revenue_stream_id
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__revenue_stream_id %}
The revenue stream ID that groups related product codes together.
Manually modified revenue streams so that we have a many-to-one relationship between product_code and revenue_stream_id.
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__original_revenue_stream_ids_array %}
Array of original revenue_stream_ids that comprise of the revenue_stream_id.
Since we manually modified revenue streams so that we have a many-to-one relationship between product_code and revenue_stream_id.
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__product_codes_mapped_array %}
Array of all product codes that belong to this revenue stream ID
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__product_codes_mapped %}
Comma-separated list of all product codes that belong to this revenue stream
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__has_realization_comparison %}
There is a realization comparison only when committed revenue > 0 and the committed product is mapped to a revenue stream.
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__net_realized_commitment_usd %}
Revenue recognized for Revenue Streams that have Committed Revenue.
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__gross_realized_commitment_usd %}
Net Realized Commitment capped at Committed Revenue.
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__under_realized_commitment_usd %}
If Committed Revenue is greater than Net Realized Commitment,
then it is Committed Revenue minus Net Realized Commitment.
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__over_realized_commitment_usd %}
If Net Realized Commitment is greater than Committed Revenue,
then it is Net Realized Commitment minus Committed Revenue.
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__has_recurring_realization_comparison %}
There is a recurring realization comparison only when committed recurring revenue > 0 and the committed product is mapped to a revenue stream.
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__net_realized_recurring_commitment_usd %}
Recurring Revenue recognized for Revenue Streams that have Committed Recurring Revenue.
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__gross_realized_recurring_commitment_usd %}
Net Realized Recurring Commitment capped at Committed Recurring Revenue.
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__under_realized_recurring_commitment_usd %}
If Committed Recurring Revenue is greater than Net Realized Recurring Commitment,
then it is Committed Recurring Revenue minus Net Realized Recurring Commitment.
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__over_realized_recurring_commitment_usd %}
If Net Realized Recurring Commitment is greater than Committed Recurring Revenue,
then it is Net Realized Recurring Commitment minus Committed Recurring Revenue.
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__activated_comparison_month %}
Determines the month of comparison used to calculate net_ and gross_activated_recurring_revenue_usd.
For past completed months, use the same month.
For the current and future months, use the latest completed month.
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__net_activated_recurring_revenue_usd %}
The actual or estimated recurring revenue realized.
For past completed months, it is equal to Net Realized Recurring Commitment excluding Unrealized Commitment Fees in that month.
For the current and future months, use the amount from the latest completed month (making this an estimate).
The exact month of comparison is activated_comparison_month.
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__gross_activated_recurring_revenue_usd %}
Same logic used in net_activated_recurring_revenue_usd, but is capped at Committed Recurring Revenue.
{% enddocs %}

{% docs rpt_order_form_revenue_stream_realization_monthly__activatable_recurring_revenue_usd %}
Estimates the amount of Committed Recurring Revenue that can be converted into client spending, which the client is not yet spending today.  
Difference between committed_recurring_revenue_usd and gross_activated_recurring_revenue_usd.
Can't be a negative amount.
{% enddocs %}
