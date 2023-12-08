# int_deel_advances_repaid_by_failed_invoices

{% docs int_deel_advances_repaid_by_failed_invoices__advance_id %}
Primary key. References public.advances.id
{% enddocs %}

{% docs int_deel_advances_repaid_by_failed_invoices__profile_id %}
Contractor profile ID. References public.profile.id
{% enddocs %}

{% docs int_deel_advances_repaid_by_failed_invoices__failed_invoice_ids %}
List of IDs of the failed transactions that were supposed to settle (at least partly) the advance
{% enddocs %}

{% docs int_deel_advances_repaid_by_failed_invoices__failed_transaction_ids %}
List of IDs of the failed invoices that were supposed to settle (at least partly) the advance
{% enddocs %}
