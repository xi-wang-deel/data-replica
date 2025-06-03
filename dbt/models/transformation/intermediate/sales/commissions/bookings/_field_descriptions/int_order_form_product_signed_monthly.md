# int_order_form_product_signed_monthly

{% docs int_order_form_product_signed_monthly__unique_key %}
Unique key generated from reporting_month, organization_id, business_unit, and primary_product_code
{% enddocs %}

{% docs int_order_form_product_signed_monthly__reporting_month %}
Month of the signed_date of the order form.
{% enddocs %}

{% docs int_order_form_product_signed_monthly__signed_order_forms_acv %}
Committed Recurring Revenue divided by Order Form's Primary Product's duration (in years), attributed to the Order Form's Signed Month.
{% enddocs %}

{% docs int_order_form_product_signed_monthly__signed_order_forms_annual_run_rate_usd %}
Annualized Committed Recurring Revenue based on line items active in the last month of the order form,
or annual line items in the last year of the order form.
Attributed to the Order Form's Signed Month.
{% enddocs %}

{% docs int_order_form_product_signed_monthly__signed_order_forms_tcv %}
Total Committed Revenue of the Order Form, attributed to the Order Form's Signed Month.
{% enddocs %}
