# stg_seeds_business_units_product_code_mapping

{% docs stg_seeds_business_units_product_code_mapping__is_recurring %}
True/False if the product_code is considered recurring.
{% enddocs %}

{% docs stg_seeds_business_units_product_code_mapping__is_primary_recurring %}
True/False if the product_code is recurring and drives the seat based pricing.
For example, GP has quantities for different fees, but only the quantity from the GP Payroll Employee Fee is relevant for determining the number of GP seats.  
{% enddocs %}

{% docs stg_seeds_business_units_product_code_mapping__revenue_stream_id %}
The revenue stream ID assigned in dim_revenue_streams that is related to the product_code.
{% enddocs %}