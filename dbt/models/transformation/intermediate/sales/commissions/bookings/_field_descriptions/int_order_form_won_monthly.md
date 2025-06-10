# int_order_form_won_monthly

{% docs int_order_form_won_monthly__unique_key %}
Unique key generated from reporting_month and organization_id
{% enddocs %}

{% docs int_order_form_won_monthly__reporting_month %}
Month of the won_date of the order form.
{% enddocs %}

{% docs int_order_form_won_monthly__total_acv %}
Committed Recurring Revenue divided by Order Form Duration (in years), attributed to the Order Form's Won Month.
{% enddocs %}

{% docs int_order_form_won_monthly__new_commit_acv %}
Committed Recurring Revenue divided by Order Form Duration (in years), attributed to the Order Form's Won Month.
Includes all types of Order Forms that are not Renewals, which are New Business, Expansion, Supersede, Co-term.
{% enddocs %}

{% docs int_order_form_won_monthly__renewal_acv %}
Committed Recurring Revenue divided by Order Form Duration (in years), attributed to the Order Form's Won Month.
Only includes Auto-Renewals and Sales Led Renewals.
{% enddocs %}