# rpt_product_pipeline_sales_forecast

{% docs rpt_product_pipeline_sales_forecast__coalesced_line_item_quantity %}
Coalesce of line_item_quantity_first_pay_cycle and line_item_quantity in salesforce_opportunity_line_items
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__pipeline_class %}
Classification of how far along a contract is on the sales->onboarding pipeline
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__is_stale_opportunity %}
True if opportunity has not progressed for twice the average stage duration
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__naive_start_date %}
Coalesce of order_form_start_date and opportunity_close_date in salesforce_opportunity_line_items
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__estimated_start_date %}
Estimate of onboarding start date based on current opportunity stage
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__later_naive_or_estimated_start_date %}
Maximum of naive_start_date and estimated_start_date
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__is_unrealistic_later_start_date %}
True if later_naive_or_estimated_start_date is unrealistic
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__adjusted_estimated_start_date %}
Final estimate of onboarding's start date
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__num_days_estimated_to_onboarding %}
Typical number of days to onboarding from stage
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__num_days_estimated_in_stage %}
Typical number of days on current stage
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__adjusted_quantity %}
quantity_sales * typical win rates for sales stage
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__adjusted_entity_quantity %}
1 * typical win rates for sales stage if opportunity_type = 'New Business'
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__mrr %}
adjusted_quantity * median_net_price
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__median_net_price %}
Median net price at product name/country grain
{% enddocs %}
