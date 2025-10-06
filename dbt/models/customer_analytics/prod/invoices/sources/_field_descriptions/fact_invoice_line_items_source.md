# fact_invoice_line_items_source.md

{% docs fact_invoice_line_items_source__invoice_id %}
Reference to public.invoice(id)
{% enddocs %}

{% docs fact_invoice_line_items_source__line_item_id %}
Internal identifier for each line item as seen on the invoice
{% enddocs %}

{% docs fact_invoice_line_items_source__public_id %}
System public id
{% enddocs %}

{% docs fact_invoice_line_items_source__refunded_line_item_id %}
ID of refunded line item
{% enddocs %}

{% docs fact_invoice_line_items_source__report_id %}
Public id of hourly or service report
{% enddocs %}

{% docs fact_invoice_line_items_source__amount_refunded %}
Total amount already refunded on this invoice
{% enddocs %}

{% docs fact_invoice_line_items_source__description %}
Invoice item description
{% enddocs %}

{% docs fact_invoice_line_items_source__original_currency %}
Original currency for the line item
{% enddocs %}

{% docs fact_invoice_line_items_source__total %}
Invoice item total
{% enddocs %}

{% docs fact_invoice_line_items_source__type %}
Invoice item type
{% enddocs %}

{% docs fact_invoice_line_items_source__is_record_deleted %}
Indicates if record was deleted from the DB
{% enddocs %}

{% docs fact_invoice_line_items_source__created_date %}
Date when the record was created
{% enddocs %}

{% docs fact_invoice_line_items_source__deleted_date %}
Date when the record was soft deleted
{% enddocs %}

{% docs fact_invoice_line_items_source__organization_uuid %}
Indicates the organization that an invoice line item was issued to / from
{% enddocs %}
