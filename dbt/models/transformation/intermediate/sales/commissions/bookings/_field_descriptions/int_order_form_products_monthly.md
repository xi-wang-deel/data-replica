# int_order_form_products_monthly

{% docs int_order_form_products_monthly__unique_key %}
Unique key looking at reporting month, opportunity id, product name
{% enddocs %}

{% docs int_order_form_products_monthly__reporting_month %}
Month from dim date for every month between line item start and end
{% enddocs %}

{% docs int_order_form_products_monthly__product_first_start_date %}
First start date for the product across the opportunity id
{% enddocs %}

{% docs int_order_form_products_monthly__past_usd %}
Committed usd for superseded opps 
{% enddocs %}

{% docs int_order_form_products_monthly__current_usd %}
Committed usd for each opportunity
{% enddocs %}

{% docs int_order_form_products_monthly__starting_rollup_month %}
Rollup month to be used to calculate the product month. The least between quote_start_date and product_first_start_date
{% enddocs %}

{% docs int_order_form_products_monthly__product_month %}
Difference between starting rollup and reporting month
{% enddocs %}

{% docs int_order_form_products_monthly__product_year %}
The year of the product month
{% enddocs %}