# report_invoice_ledger_source

{% docs report_invoice_ledger_source__unique_key %}
Unique identifier for each row (aka line item) in this table
{% enddocs %}

{% docs report_invoice_ledger_source__statement_id %}
Unique identifier for a single payment statement or refund_statement on Deel
{% enddocs %}

{% docs report_invoice_ledger_source__organization_id %}
Unique identifier for your organization
{% enddocs %}

{% docs report_invoice_ledger_source__statement_document_identifier %}
Unique identifier for the statement document, found on the actual PDF received by the customer
{% enddocs %}

{% docs report_invoice_ledger_source__invoice_id %}
Unique identifier for the child invoice or credit note associated with this statement
{% enddocs %}

{% docs report_invoice_ledger_source__refund_for_invoice_id %}
If this is a refund, references the original invoice ID that was refunded
{% enddocs %}

{% docs report_invoice_ledger_source__client_legal_entity_id %}
Unique identifier for the legal entity associated with the client, to which this invoice was issued
{% enddocs %}

{% docs report_invoice_ledger_source__deel_people_id %}
Unique identifier for the person associated with this line item
{% enddocs %}

{% docs report_invoice_ledger_source__contract_id %}
Unique identifier for the contract associated with this line item
{% enddocs %}

{% docs report_invoice_ledger_source__issued_date %}
The date when the statement was issued to the Client
{% enddocs %}

{% docs report_invoice_ledger_source__payment_received_date %}
The date when the payment from the Client was received by Deel
{% enddocs %}

{% docs report_invoice_ledger_source__invoice_currency %}
The original currency in which the invoice was issued
{% enddocs %}

{% docs report_invoice_ledger_source__payment_currency %}
The currency in which the payment was processed
{% enddocs %}

{% docs report_invoice_ledger_source__invoice_type %}
The type of invoice (e.g., payment, credit note, etc.)
{% enddocs %}

{% docs report_invoice_ledger_source__invoice_status %}
The current status of the invoice (paid, processing, credited, pending, etc.)
{% enddocs %}

{% docs report_invoice_ledger_source__invoice_amount_usd %}
The total invoice amount converted to USD using FX per payment or an estimated FX rate if prior to payment 
{% enddocs %}

{% docs report_invoice_ledger_source__line_item_type %}
The type of the line item in the statement
{% enddocs %}

{% docs report_invoice_ledger_source__line_item_description %}
Detailed description of the line item
{% enddocs %}

{% docs report_invoice_ledger_source__line_item_total %}
The total amount for the line item in original currency, which is denoted in invoice_currency
{% enddocs %}

{% docs report_invoice_ledger_source__line_item_total_usd %}
The total amount for the line item converted to USD at the payment FX rate or estimated FX rate if prior to payment
{% enddocs %}