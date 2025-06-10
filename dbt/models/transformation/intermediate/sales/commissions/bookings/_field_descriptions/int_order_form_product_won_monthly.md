# int_order_form_product_won_monthly

{% docs int_order_form_product_won_monthly__unique_key %}
Unique key generated from reporting_month, organization_id, business_unit, and primary_product_code
{% enddocs %}

{% docs int_order_form_product_won_monthly__reporting_month %}
Month of the won date of the order form.
{% enddocs %}

{% docs int_order_form_product_won_monthly__total_tcv %}
Total Committed Revenue of the Order Form, attributed to the Order Form's Won Month.
{% enddocs %}

{% docs int_order_form_product_won_monthly__total_acv %}
Committed Recurring Revenue divided by Order Form's Primary Product's duration (in years), attributed to the Order Form's Won Month.
{% enddocs %}

{% docs int_order_form_product_won_monthly__total_annual_run_rate_usd %}
Annualized Committed Recurring Revenue based on line items active in the last month of the order form,
or annual line items in the last year of the order form.
Attributed to the Order Form's Won Month.
{% enddocs %}

{% docs int_order_form_product_won_monthly__new_commit_tcv %}
Total Committed Revenue of the Order Form, attributed to the Order Form's Won Month.
Includes all types of Order Forms that are not Renewals, which are New Business, Expansion, Supersede, Co-term.
{% enddocs %}

{% docs int_order_form_product_won_monthly__new_commit_acv %}
Committed Recurring Revenue divided by Order Form's Primary Product's duration (in years), attributed to the Order Form's Won Month.
Includes all types of Order Forms that are not Renewals, which are New Business, Expansion, Supersede, Co-term.
{% enddocs %}

{% docs int_order_form_product_won_monthly__new_commit_annual_run_rate_usd %}
Annualized Committed Recurring Revenue based on line items active in the last month of the order form,
or annual line items in the last year of the order form.
Attributed to the Order Form's Won Month.
Includes all types of Order Forms that are not Renewals, which are New Business, Expansion, Supersede, Co-term.
{% enddocs %}

{% docs int_order_form_product_won_monthly__renewal_tcv %}
Total Committed Revenue of the Order Form, attributed to the Order Form's Won Month.
Only includes Auto-Renewals and Sales Led Renewals.
{% enddocs %}

{% docs int_order_form_product_won_monthly__renewal_acv %}
Committed Recurring Revenue divided by Order Form's Primary Product's duration (in years), attributed to the Order Form's Won Month.
Only includes Auto-Renewals and Sales Led Renewals.
{% enddocs %}

{% docs int_order_form_product_won_monthly__renewal_annual_run_rate_usd %}
Annualized Committed Recurring Revenue based on line items active in the last month of the order form,
or annual line items in the last year of the order form.
Attributed to the Order Form's Won Month.
Only includes Auto-Renewals and Sales Led Renewals.
{% enddocs %}
