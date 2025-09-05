# int_billing_credits_attribution

{% docs int_billing_credits_attribution__amount_dif %}
Amount difference between the invoice and the balance transaction
{% enddocs %}

{% docs int_billing_credits_attribution__amount_usd %}
Amount of the credits applied, according to fee data, in USD.
{% enddocs %}

{% docs int_billing_credits_attribution__source %}
Source of the match to invoices, shows what kind of invoice model it matches to. For PBCs (fee balance transactions), this is the type itself, because the table already maps the balance to an invoice.
{% enddocs %}

{% docs int_billing_credits_attribution__credit_type %}
Type of credit: DBC or PBC
{% enddocs %}

{% docs int_billing_credits_attribution__fee_credit_applied_usd %}
Credit amount applied, according to invoice data. Most child invoices have 0 as the applied fee, this is usually recognised at PS level.
{% enddocs %}

{% docs int_refund_statements__admin_dash_link %}
Link to the admin page of the invoice
{% enddocs %}

{% docs int_billing_credits_attribution__cancelled_at %}
The timestamp indicating exactly when the credit was cancelled. If the credit is still active or was successfully used, this field will be NULL.
{% enddocs %}

{% docs int_billing_credits_attribution__invoice_amount_lc %}
The total amount of the invoice, in its local currency, to which the credit was applied.
{% enddocs %}