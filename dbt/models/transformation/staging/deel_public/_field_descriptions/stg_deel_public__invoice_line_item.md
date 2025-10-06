# stg_deel_public__invoice_line_item

{% docs stg_deel_public__invoice_line_item__invoice_id %}
Reference to public.invoice(id)
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__line_item_id %}
Internal identifier for each line item as seen on the invoice
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__public_id %}
System public id
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__report_id %}
Public id of hourly or service report
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__amount_refunded %}
Total amount already refunded on this invoice
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__description %}
Invoice item description
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__original_currency %}
Original currency for the line item
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__original_currency_total %}
Original currency total for the line item
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__price_per_unit %}
Invoice item price per unit
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__quantity %}
Invoice item quantity
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__sub_description %}
Invoice item sub description
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__tax_rate %}
Invoice item tax rate
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__tax_type %}
Invoice item tax type
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__total %}
Invoice item total
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__type %}
Invoice item type
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__unit_type %}
Invoice item unit type
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__markup_percentage %}
Markup percentage of benefits premium
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__deleted_at %}
Timestamp when the record was soft deleted
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__updated_at %}
Timestamp when the record was updated
{% enddocs %}

{% docs stg_deel_public__invoice_line_item___fivetran_deleted %}
_fivetran deleted timestamp
{% enddocs %}

{% docs stg_deel_public__invoice_line_item___fivetran_synced %}
_fivetran sync timestamp
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__refunded_line_item_id %}
The refunded line item that this line item is associated with
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__billable_unit_value %}
The value of the billable unit for this line item where we have the most granular level a line item can be. 
Mostly of the cases are represented by the worked contract id but can be different according to the product.
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__date_service_end %}
The end date of the service period for this line item, indicating when the service coverage or billing period concludes.
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__billable_unit_key %}
A identifier that represents the specific billable unit this line item.
{% enddocs %}

{% docs stg_deel_public__invoice_line_item__date_service_start %}
The start date of the service period for this line item, indicating when the service coverage or billing period begins.
{% enddocs %}
