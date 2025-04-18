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

{% docs int_order_form_line_items__committed_usd %}
Total price / calcualated duration
{% enddocs %}