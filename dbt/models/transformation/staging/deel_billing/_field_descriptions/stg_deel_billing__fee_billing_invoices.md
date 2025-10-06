# stg_deel_billing__fee_billing_invoices

{% docs stg_deel_billing__fee_billing_invoices__sequence_id %}
Primary key.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_invoices__invoice_oid %}
Reference to invoices(public id).
{% enddocs %}

{% docs stg_deel_billing__fee_billing_invoices__fee_billing_setting_id %}
Reference to billing.fee_billing_settings (id), will be populated to know which billing setting it belongs to once billed.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_invoices__billing_type %}
Cycle means several inputs will be sent over time for the same invoice, one off is a offcycle fee invoice usually issued right after submission.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_invoices__cycle_identifier %}
Same cycle identifier implies that multiple inputs will be submitted over time for a particular cycle invoice using that identification. It applies to cycle invoices only.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_invoices__invoice_issue_date %}
End date for the billing period, this is when invoice will be issued.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_invoices__created_at %}
Date when the record was created.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_invoices__updated_at %}
Date when the record was updated.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_invoices__billed_at %}
Date when the data was processed and billed.
{% enddocs %}

{% docs stg_deel_billing__fee_billing_invoices__exchange_rates %}
The exchange rates used to calculate the invoice total.
{% enddocs %}
