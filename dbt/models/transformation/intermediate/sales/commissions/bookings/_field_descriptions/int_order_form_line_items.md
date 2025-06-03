# int_order_form_line_items

{% docs int_order_form_line_items__unique_key %}
Unique key looking at reporting month, opportunity id, product name
{% enddocs %}

{% docs int_order_form_line_items__primary_product_code %}
Primary product code mapped to the product code via the seed for product and business units
{% enddocs %}

{% docs int_order_form_line_items__business_unit %}
Business unit mapped to the product code via the seed for product and business units
{% enddocs %}

{% docs int_order_form_line_items__product_category_comp %}
Product category specific to compensation mapped via the seed for product and business units
{% enddocs %}

{% docs int_order_form_line_items__is_product_sor %}
Flag to determine if the product is system of record mapped via the seed for product and business units
{% enddocs %}

{% docs int_order_form_line_items__is_product_credit_eligible %}
Flag to determine if the product is eligible for compensation mapped via the seed for product and business units
{% enddocs %}

{% docs int_order_form_line_items__is_annual_product %}
Flag to determine if the product is annual or not
{% enddocs %}

{% docs int_order_form_line_items__product_credit_type %}
If the product category for comp is 'OTHER' then this is NA otherwise cross_sell_eligibility
{% enddocs %}

{% docs int_order_form_line_items__line_item_start_month %}
Month the product starts. If the product is annual then it takes the order form start date, if not an annual product then it takes either the order form start or quote start
{% enddocs %}

{% docs int_order_form_line_items__line_item_end_month %}
Month the product ends. If the product is annual then it takes the last day of the order form start date, if not an annual product then it takes either the order form end or quote start date
{% enddocs %}

{% docs int_order_form_line_items__calculated_duration %}
The difference between the line item end and start
{% enddocs %}

{% docs int_order_form_line_items__final_product_month %}
For a particular order form and product_code, this is the max line_item_end_month.
This is used for renewal compensation calculations to determine the run-rate MRR for each product in the order form. 
{% enddocs %}

{% docs int_order_form_line_items__final_line_item_month %}
For a particular order form, this is the max line_item_end_month. This is deriving the final month of the order form based on line items.
This is used for a generic run rate calculation based on the opportunity.
The assumption is the final month is when the order form is fully ramped, and any products in the "final month" will be used indefinitely into the future. 
{% enddocs %}

{% docs int_order_form_line_items__is_recurring %}
Whether the product code is considered a recurring 
{% enddocs %}

{% docs int_order_form_line_items__committed_revenue_usd %}
Total committed revenue, including both recurring and one-time commitments
{% enddocs %}

{% docs int_order_form_line_items__committed_recurring_revenue_usd %}
Total committed revenue, if the product is recurring
{% enddocs %}

{% docs int_order_form_line_items__committed_one_time_revenue_usd %}
Committed revenue that are one-time, which includes all non-recurring revenue
{% enddocs %}

{% docs int_order_form_line_items__committed_monthly_revenue_usd %}
Committed revenue divided by the duration of the line item (in months).
For one-time fees, this is unchanged.
For recurring items (or fees over multiple months), this is the monthly revenue.
{% enddocs %}

{% docs int_order_form_line_items__committed_monthly_recurring_revenue_usd %}
Committed recurring revenue divided by the duration of the line item (in months).
This is the monthly recurring revenue of the line item.
{% enddocs %}

{% docs int_order_form_line_items__committed_annual_recurring_revenue_usd %}
Committed ARR. Equal to Committed MRR * 12.
{% enddocs %}

{% docs int_order_form_line_items__committed_monthly_run_rate_usd %}
Includes (1) non-annual line items that were active in the final_line_item_month,
and (2) annual products that were active within 12 months of the final_line_item_month.
For non-annual line items, we use the committed monthly recurring revenue.
For annual line items, we divide the committed monthly recurring revenue by 12.
{% enddocs %}

{% docs int_order_form_line_items__committed_annual_run_rate_usd %}
Equal to the committed_monthly_run_rate_usd * 12.
{% enddocs %}

{% docs int_order_form_line_items__quantity_type %}
'primary_recurring' for the main products that drive the seat-based pricing.
'secondary_recurring' for add-on products.
'one-time' for one-time products.
{% enddocs %}

{% docs int_order_form_line_items__committed_quantity %}
Listed quantity in the opportunity line item. For recurring line items, this is the monthly quantity
{% enddocs %}

{% docs int_order_form_line_items__committed_primary_recurring_quantity %}
Committed quantity, only for the main products that drive seat pricing. See 'Quantity Type' field
{% enddocs %}