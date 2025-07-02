# int_dbc_used_allocation

{% docs int_dbc_used_allocation__fee_applied_amount_usd %}
Total fee applied to the payment statement using deel billing credits
{% enddocs %}

{% docs int_dbc_used_allocation__redistributed_fee_amount_usd %}
Redistributed amount that was consumed using deel billing  credits at the child invoice level. This is done by checking the percentage of the total PS that each CI had, and then applying the same percentage on top of it to the CI amount
{% enddocs %}

{% docs int_dbc_used_allocation__total_child_invoice_amount_per_statement %}
Sum of the amount of the child invoices in the payment statement
{% enddocs %}