# rpt_order_form_revenue_comparison_monthly

{% docs rpt_order_form_revenue_comparison_monthly__unique_key %}
A unique id created from reporting_month, organization_id, and primary_product_code
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__reporting_month %}
The month to compare commitment and realized commitment.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__count_primary_products_this_month %}
Number of primary products for this organization this month.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__actual_revenue %}
Reported Revenue for the Reporting Month, Organization ID, and Primary Product.
Only includes revenue streams with a Primary Product Code, and includes Unrealized Commitment Fees.
If the primary_product_code is 'missing_product' and the count of products is equal to 1 (i.e. there is no committed revenues for another product that month), then Actual Revenue is calculated without considering Primary Product.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__actual_recurring_revenue %}
Same as Actual Revenue, but only includes revenue streams that are considered Recurring in dim_revenue_stream.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__unrealized_commitment_fee %}
Unrealized Commitment Fees that were recognized as Revenue that month.
Included in Actual Revenues, Realized Commitment metrics, and also the Recurring versions of these metrics.
Excluded from Net and Gross Activated Recurring Revenue Estimate.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__net_realized_commitment %}
Reported Recurring Revenue for Primary Products that have Committed Recurring Revenue.
A comparison is only made when either the primary_product_code is not 'other', or if the primary_product_code is 'missing_product' and the count of products is equal to 1 (i.e. there is no committed revenues for another product that month). 
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__gross_realized_commitment %}
Net Realized Commitment capped at Committed Revenue.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__under_realized_commitment %}
Committed Revenue minus Gross Realized Commitment.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__over_realized_commitment %}
If Net Realized Commitment is greater than Committed Revenue, then it is Net Realized Commitment minus Committed Revenue.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__committed_no_comparison %}
The Committed Revenue that does not have a Net Realized Commitment comparison. See Net Realized Commitment for the scenarios where we don't make a comparison.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__net_realized_recurring_commitment %}
Reported Recurring Revenue for Primary Products that have Committed Recurring Revenue.
A comparison is only made when either the primary_product_code is not 'other', or if the primary_product_code is 'missing_product' and the count of products is equal to 1 (i.e. there is no committed revenues for another product that month). 
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__gross_realized_recurring_commitment %}
Net Realized Recurring Commitment capped at Committed Recurring Revenue.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__under_realized_recurring_commitment %}
Committed Recurring Revenue minus Gross Realized Recurring Commitment.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__over_realized_recurring_commitment %}
If Net Realized Recurring Commitment is greater than Committed Recurring Revenue, then it is Net Realized Recurring Commitment minus Committed Recurring Revenue.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__recurring_committed_no_comparison %}
The Committed Recurring Revenue that does not have a Net Realized Recurring Commitment comparison. See Net Realized Recurring Commitment for the scenarios where we don't make a comparison.
{% enddocs %}


{% docs rpt_order_form_revenue_comparison_monthly__number_opportunities %}
Number of Order Form opportunity_id's this month for this organization and primary_product_code.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__has_multiple_opportunities %}
Whether an organization has multiple Order Forms this month with the same primary product.
If true, then not all the revenue can be associated with the ID chosen in the opportunity_id field.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__opportunity_id %}
Single Order Form Opportunity ID that was active for the given month, organization, and primary product. If there are multiple opportunities, then the one with the maximal signature date is chosen.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__list_opportunity_ids %}
Comma separated list of all Order Form opportunity_id's that had committed revenue this month for this organization_id and primary_product_code.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__opportunity_product_committed_start_month %}
For the chosen opportunity_id and primary_product_code, provides the first committed revenue month. 
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__is_opportunity_product_committed_start_month %}
Boolean field for when the reporting_month is equal to opportunity_product_committed_start_month.
I.e. this month is the first month that the opportunity's product has Committed Revenue.
Since this model's grain is monthly, this field can be used to aggregate metrics for on unique opportunity_id's, i.e. averaging 'months_to_realized'. 
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__first_realized_month %}
The first month when Revenue was Realized for this opportunity and product. This month is always on or after the Committed Start Month.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__had_first_realized_month %}
Boolean field for whether this opportunity and product had realized revenue (all-time).
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__months_to_realized %}
Number of months between the Committed Start Month and First Realized Month. The minimum value is 0 (when both are in the same month).
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__is_realized_in_committed_start_month %}
When Months to Realized is 0.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__is_realized_in_committed_start_month_or_next_month %}
When Months to Realized is 0 or 1.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__months_since_committed_start_month %}
Number of months between the Committed Start Month and the current month.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__has_revenue_comparison %}
Logic for whether we can determine the Realized Commitment for the given organization and primary_product_code.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__has_missing_product_only %}
For the Organization and Reporting Month, the only Commitment is an Admin-only OF without product allocations.
In these scenarios, Realized Commitment compares all Primary Product Revenue.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__activated_comparison_month %}
Determines the month of comparison used to calculate net_ and gross_activated_recurring_revenue_estimate.
For past completed months, use the same month.
For the current and future months, use the latest completed month.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__net_activated_recurring_revenue_estimate %}
The actual or estimated recurring revenue realized.
For past completed months, it is equal to Net Realized Recurring Commitment excluding Unrealized Commitment Fees in that month.
For the current and future months, use the amount from the latest completed month (making this an estimate).
The exact month of comparison is activated_comparison_month.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__gross_activated_recurring_revenue_estimate %}
Same logic used in net_activated_recurring_revenue_estimate, but is capped at Committed Recurring Revenue.
{% enddocs %}

{% docs rpt_order_form_revenue_comparison_monthly__activatable_recurring_revenue %}
Estimates the amount of Committed Recurring Revenue that can be converted into client spending, which the client is not yet spending today.  
Difference between committed_recurring_revenue and gross_activated_recurring_revenue_estimate.
Can't be a negative amount.
{% enddocs %}
