# int_prepaid_billing_invoices

{% docs int_prepaid_billing_invoices__unique_key %}
Unique key looking at client contract id, period, invoice id 
{% enddocs %}

{% docs int_prepaid_billing_invoices__invoice_paid_at_local %}
Converts the timestamp on the invoice paid to be at the timezone local to the org. Needed for compensation purposes
{% enddocs %}

{% docs int_prepaid_billing_invoices__contract_created_at_local %}
Converts the timestamp on the contract created to be at the timezone local to the org. Needed for compensation purposes
{% enddocs %}

{% docs int_prepaid_billing_invoices__billing_period %}
Takes the period of billing from the pre paid client contract billing period start dates
{% enddocs %}

{% docs int_prepaid_billing_invoices__billing_year %}
If there is a set number of invoices per year, then calculate billing year based on the invoice's billing period.
Otherwise compare the billing period start dates to the contract's start date.
Minimum value is 1.
{% enddocs %}

{% docs int_prepaid_billing_invoices__contract_length_years %}
Difference between start and end dates for the contract
{% enddocs %}

{% docs int_prepaid_billing_invoices__contract_id_with_status %}
The contract ID concatenated with the status as a single capital e.g. A for active, C for cancelled
{% enddocs %}

{% docs int_prepaid_billing_invoices__total_order_cost %}
Sum of all amounts in the client contract (prepaid amount, granted amount, loyalty credits, partner credits)
{% enddocs %}