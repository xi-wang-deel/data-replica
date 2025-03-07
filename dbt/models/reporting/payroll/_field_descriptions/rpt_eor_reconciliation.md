# rpt_eor_reconciliation

{% docs rpt_eor_reconciliation__unique_key %}
Table unique key. It is the concatenation of first_day_of_month, contract_id, g2n_report_item_id, invoice_id and invoice_component_type.
Need all fields because for the same month, the same contract, for the same invoice, can have more than one g2n report item in off cycles.
{% enddocs %}

{% docs rpt_eor_reconciliation__first_day_of_month %}
Represents the first day of the month in the date format yyyy-mm-dd and represents the month of invoice issued at.
{% enddocs %}

{% docs rpt_eor_reconciliation__contract_id %}
Contract identification
{% enddocs %}

{% docs rpt_eor_reconciliation__contract_oid %}
Hashed ID for the contract, used on Deel Platform.
{% enddocs %}

{% docs rpt_eor_reconciliation__payroll_legal_entity_id %}
Legal entity identification
{% enddocs %}

{% docs rpt_eor_reconciliation__legal_entity_name %}
Legal entity name
{% enddocs %}

{% docs rpt_eor_reconciliation__invoice_id %}
Invoice identification
{% enddocs %}

{% docs rpt_eor_reconciliation__invoice_oid %}
Hashed ID for the invoice, used on Deel Platform
{% enddocs %}

{% docs rpt_eor_reconciliation__g2n_report_item_id %}
FK to public.g2n_report_item database. Identifies the contract for a specific G2N report
{% enddocs %}

{% docs rpt_eor_reconciliation__g2n_report_id %}
G2N report identification
{% enddocs %}

{% docs rpt_eor_reconciliation__payroll_event_external_id %}
Payroll cycle identification
{% enddocs %}

{% docs rpt_eor_reconciliation__payroll_event_type %}
Type of payroll cycle. It could be REGULAR or OFF CYCLE
{% enddocs %}

{% docs rpt_eor_reconciliation__invoice_currency %}
Currency of the invoice
{% enddocs %}

{% docs rpt_eor_reconciliation__invoice_currency_fx_rate %}
FX rate of the invoice currency and USD 
{% enddocs %}

{% docs rpt_eor_reconciliation__is_invoice_paid %}
TRUE if the invoice was paid
{% enddocs %}

{% docs rpt_eor_reconciliation__invoice_paid_at %}
Timestamp when the invoice was paid
{% enddocs %}

{% docs rpt_eor_reconciliation__cycle_start_date %}
First date of the payroll cycle
{% enddocs %}

{% docs rpt_eor_reconciliation__cycle_end_date %}
Last date of the payroll cycle
{% enddocs %}

{% docs rpt_eor_reconciliation__invoice_component_type %}
Component of the invoice. "TOTAL" represents the sum of all invoice components
{% enddocs %}

{% docs rpt_eor_reconciliation__invoice_component_amount %}
Invoice component amount. For TOTAL, it is the invoice amount
{% enddocs %}

{% docs rpt_eor_reconciliation__g2n_amount %}
The payroll amount that employer should be invoiced for payroll component described in the invoices for contracts without FX conversion.
For contracts with FX conversion, the G2N amount should be converted to the contract currency
{% enddocs %}

{% docs rpt_eor_reconciliation__diff_invoice_g2n %}
Difference between the invoice component and g2n component, using the contract currency to compare
{% enddocs %}

{% docs rpt_eor_reconciliation__diff_invoice_g2n_usd %}
Difference between the invoice component and g2n component, in USD
{% enddocs %}

{% docs rpt_eor_reconciliation__reconciliation_status %}
Status of the difference between invoice component and g2n component.
"invoiced_correctly" means that the invoice is at the same value as the g2n, 
"over_invoiced" for invoices with a value higher than the G2N and 
"under_invoiced" for invoices with a value lower than the G2N
{% enddocs %}

{% docs rpt_eor_reconciliation__payroll_legal_entity_country_code %}
Country, in alpha 2 format, of the entity running the payroll
{% enddocs %}

{% docs rpt_eor_reconciliation__g2n_funding_amount %}
The funding amount included in G2N report
{% enddocs %}

{% docs rpt_eor_reconciliation__diff_invoice_g2n_funding %}
Difference between the invoice component and g2n funding amount, using the contract currency to compare
{% enddocs %}

{% docs rpt_eor_reconciliation__diff_invoice_g2n_funding_usd %}
Difference between the invoice component and g2n funding amount, in USD
{% enddocs %}

{% docs rpt_eor_reconciliation__funding_reconciliation_status %}
Status of the difference between invoice component and g2n funding amount.
"invoiced_correctly" means that the invoice is at the same value as the g2n, 
"over_invoiced" for invoices with a value higher than the G2N and 
"under_invoiced" for invoices with a value lower than the G2N
{% enddocs %}

{% docs rpt_eor_reconciliation__is_entity_validated %}
Boolean field to identify the entity IDs validated in the EOR reconciliation project with accounting ops team 
{% enddocs %}

{% docs rpt_eor_reconciliation__invoice_issued_at %}
Date when the invoice was issued  
{% enddocs %}

{% docs rpt_eor_reconciliation__contract_fx_rate %}
The FX rate used for currency conversion for contracts with it enabled
{% enddocs %}

{% docs rpt_eor_reconciliation__contract_fx_conversion_date %}
The date of FX rate used for currency conversion for contracts with it enabled
{% enddocs %}

{% docs rpt_eor_reconciliation__contract_fx_destination_currency %}
The destination currency of the FX conversion
{% enddocs %}

{% docs rpt_eor_reconciliation__contract_fx_source_currency %}
The source currency of the FX conversion
{% enddocs %}

{% docs rpt_eor_reconciliation__g2n_amount_contract_currency %}
The payroll amount that employer should be invoiced for payroll component described in the invoices
{% enddocs %}

{% docs rpt_eor_reconciliation__g2n_funding_amount_contract_currency %}
The G2N funding amount in contract currency
{% enddocs %}

{% docs rpt_eor_reconciliation__client_legal_entity_id %}
The entity id of the EOR client
{% enddocs %}

{% docs rpt_eor_reconciliation__client_entity_name %}
The name of entity of the EOR client
{% enddocs %}