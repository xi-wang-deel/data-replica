# rpt_product_pipeline_sales_forecast

{% docs rpt_product_pipeline_sales_forecast__coalesced_line_item_quantity %}
Coalesce of line_item_quantity_first_pay_cycle and line_item_quantity in salesforce_opportunity_line_items
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__median_net_price %}
Median net price at product name/country grain
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__num_days_estimated_to_onboarding_hard_coded %}
Typical number of days to onboarding from stage hard coded
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__num_days_estimated_to_onboarding_dynamic %}
Number of days to onboarding from stage dynamically estimated
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__num_days_estimated_implementation_hard_coded %}
Typical number of days for implementation duration hard coded
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__num_days_estimated_implementation_dynamic %}
Number of days for implementation duration dynamically estimated
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__estimated_gld_hard_coded %}
Estimated go live date using hard coded values
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__estimated_gld_dynamic %}
Estimated go live date using dynamically estimated values
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__naive_gld %}
Coalesce of order_form_start_date and opportunity_close_date in salesforce_opportunity_line_items for stages Mutual Agreement/ Onboarding/ Closed Won. For other stages, opportunity_close_date in salesforce_opportunity_line_items 
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__later_naive_or_estimated_gld_hard_coded %}
Latest between naive gld or estimated_gld_hard_coded
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__later_naive_or_estimated_gld_dynamic%}
Latest between naive_gld or estimated_gld_dynamic
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__later_naive_or_estimated_gld_hard_coded_buffer%}
later_naive_or_estimated_gld_hard_coded with buffer
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__later_naive_or_estimated_gld_hard_coded_no_buffer%}
later_naive_or_estimated_gld_hard_coded without buffer
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__later_naive_or_estimated_gld_dynamic_buffer%}
later_naive_or_estimated_gld_dynamic with buffer
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__later_naive_or_estimated_gld_dynamic_no_buffer%}
later_naive_or_estimated_gld_dynamic without buffer
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__naive_gld_buffer%}
naive_gld with buffer
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__naive_gld_no_buffer%}
naive_gld without buffer
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__buffer_value%}
Values for the conservative buffer
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__winrate %}
Hardcoded winrates based on historical analysis. Only populated for gp and eor products
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__adjusted_quantity %}
quantity_sales * typical win rates for sales stage
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__adjusted_entity_quantity %}
1 * typical win rates for sales stage
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__mrr %}
adjusted_quantity * median_net_price
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__dynamic_avg_winrate_6_month %}
Average winrate at current Salesforce stage. Calculated at opportunity_type/opportunity_owner_region/product_code/stage_name grain
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__hardcoded_days_estimated_in_stage %}
Hard coded estimation of number of days in each stage
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__hardcoded_is_stale_opportunity %}
Flag is stale opportunity with hardcoded estimation
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__dynamic_avg_days_to_next_stage %}
Dynamic estimation of number of days until next stage
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__dynamic_avg_days_to_onboarding %}
Dynamic estimation of number of days until onboarding from current stage
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__dynamic_avg_days_to_go_live %}
Dynamic estimation of number of days until go live from current stage
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__dynamic_is_stale_opportunity %}
Flag is stale opportunity with dynamic estimation
{% enddocs %}

{% docs rpt_product_pipeline_sales_forecast__expected_mrr %}
Expected line item MRR
{% enddocs %}