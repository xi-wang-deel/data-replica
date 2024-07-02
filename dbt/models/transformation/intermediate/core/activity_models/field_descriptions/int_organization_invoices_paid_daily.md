## int_organization_invoices_paid_daily

{% docs int_organization_invoices_paid_daily__unique_key %}
Unique id for a record. A surrogate key created from date, organization, and business unit, and primary product code.
{% enddocs %}

{% docs int_organization_invoices_paid_daily__reporting_date %}
Day that the organization's revenue activity occurred, sourced from the invoice paid_at field
{% enddocs %}

{% docs int_organization_invoices_paid_daily__organization_id %}
Deel organization identifier, sourced from the invoice object
{% enddocs %}

{% docs int_organization_invoices_paid_daily__invoices_paid %}
Total number of invoices paid for an organization on a given day
{% enddocs %}

{% docs int_organization_invoices_paid_daily__invoice_paid_amount_usd %}
Invoice $ amount paid for an organization on a given day
{% enddocs %}
