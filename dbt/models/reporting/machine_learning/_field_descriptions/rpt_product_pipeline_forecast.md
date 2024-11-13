# rpt_product_pipeline_forecast

{% docs rpt_product_pipeline_forecast__coalesced_line_item_quantity %}
Coalesce of line_item_quantity_first_pay_cycle and line_item_quantity in salesforce_opportunity_line_items
{% enddocs %}

{% docs rpt_product_pipeline_forecast__employees_onboarded %}
Sum of employees onboarded in Gainsight projects for an entity
{% enddocs %}

{% docs rpt_product_pipeline_forecast__median_net_price %}
Median net price at product name/country grain
{% enddocs %}

{% docs rpt_product_pipeline_forecast__num_active_contracts %}
Count of contracts that ara active in the last month for an entity
{% enddocs %}

{% docs rpt_product_pipeline_forecast__num_active_contracts_parallel %}
Count of parallel contracts that are active in the last month for an entity
{% enddocs %}

{% docs rpt_product_pipeline_forecast__pipeline_class %}
Classification of how far along a contract is on the sales->onboarding pipeline
{% enddocs %}

{% docs rpt_product_pipeline_forecast__is_stale_opportunity %}
True if opportunity has not progressed for twice the average stage duration
{% enddocs %}

{% docs rpt_product_pipeline_forecast__naive_start_date %}
Coalesce of order_form_start_date and opportunity_close_date in salesforce_opportunity_line_items
{% enddocs %}

{% docs rpt_product_pipeline_forecast__estimated_start_date %}
Estimate of onboarding start date based on current opportunity stage
{% enddocs %}

{% docs rpt_product_pipeline_forecast__later_naive_or_estimated_start_date %}
Maximum of naive_start_date and estimated_start_date
{% enddocs %}

{% docs rpt_product_pipeline_forecast__is_unrealistic_later_start_date %}
True if later_naive_or_estimated_start_date is unrealistic
{% enddocs %}

{% docs rpt_product_pipeline_forecast__adjusted_estimated_start_date %}
Final estimate of onboarding's start date
{% enddocs %}

{% docs rpt_product_pipeline_forecast__num_days_estimated_to_onboarding %}
Typical number of days to onboarding from stage
{% enddocs %}

{% docs rpt_product_pipeline_forecast__num_days_estimated_in_stage %}
Typical number of days on current stage
{% enddocs %}

{% docs rpt_product_pipeline_forecast__coalesced_go_live_date %}
Coalesce of actual_go_live_date and planned_go_live_date in cs_onboarding
{% enddocs %}

{% docs rpt_product_pipeline_forecast__quantity_sales %}
Equal to coalesced_line_item_quantity if onboarding has yet to begin, 0 otherwise
{% enddocs %}

{% docs rpt_product_pipeline_forecast__quantity_onboarding %}
Equal to employees_onboarded if none of the contracts are on Deel HR yet, 0 otherwise
{% enddocs %}

{% docs rpt_product_pipeline_forecast__adjusted_quantity_sales %}
quantity_sales * typical win rates for sales stage
{% enddocs %}

{% docs rpt_product_pipeline_forecast__mrr_sales %}
quantity_sales * median_net_price
{% enddocs %}

{% docs rpt_product_pipeline_forecast__mrr_onboarding %}
quantity_onboarding * median_net_price
{% enddocs %}

{% docs rpt_product_pipeline_forecast__mrr_total %}
mrr_sales + mrr_onboarding
{% enddocs %}