# stg_deel_public__payment_child_invoices

{% docs payment_child_invoices__payment_child_invoice_id %}
Surrogate key created from root_invoice_id and child_invoice_id.
{% enddocs %}

{% docs payment_child_invoices__root_invoice_id %}
The ID of the root invoice.
{% enddocs %}

{% docs payment_child_invoices__child_invoice_id %}
The ID of the child invoice, it's possible the related root invoice of a paid child invoice is pending meaning it was a quote that was never paid, in these cases please use the root_invoice_id relation in the invoice table to know the final relation.
{% enddocs %}

{% docs payment_child_invoices__amount %}
The original amount the child invoice had when the root invoice was created, used to validate the invoices amount don't change in the middle of the mass pay flow.
{% enddocs %}

{% docs payment_child_invoices__currency %}
The original currency the child invoice had when the root invoice was created, used to validate the invoices currency don't change in the middle of the mass pay flow.
{% enddocs %}