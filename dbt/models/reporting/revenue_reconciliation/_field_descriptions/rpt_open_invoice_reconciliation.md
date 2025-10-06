# rpt_open_invoice_reconciliation

{% docs rpt_open_invoice_reconciliation__ns_invoice_id %}
Invoice id from netsuite.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__platform_invoice_id %}
Invoice id from fact_invoices.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__contract_id %}
Id of the contract coming from the platform invoice.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__parent_invoice_id %}
Parent invoice id.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__adjusted_parent_invoice_id %}
Adjusted parent invoice id.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__admin_dash_link %}
Link to the invoice on admin
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__ns_je_link %}
Link to the journal entry on netsuite
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__deel_organization_type %}
Organization type from the invoice.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__invoice_status %}
Invoice status from the child invoice.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__parent_invoice_status %}
Invoice status from the parent invoice.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__match_case_description %}
Describes the matching case between deposit data and NetSuite data based on date and amount comparisons
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__reconciliation_direction %}
Direction of the reconciliation: platform_to_ns or ns_to_platform.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__ns_journal_type %}
Journal type from NetSuite
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__is_invoice_open_eoy_2023 %}
Boolean indicating if an invoice was open (issued but not paid) on the EOY 2023.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__is_invoice_paid_date_match %}
Boolean indicating if the pay date from fact_invoice is matching the netsuite transacted date.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__is_invoice_issued_date_match %}
Boolean indicating if the issued date from fact_invoice is matching the netsuite transacted date.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__is_ns_invoice_missing %}
Boolean indicating if the invoice is in fact_invoice but missing in ns.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__is_lc_amount_approximate_match %}
Boolean indicating if invoice amount is matching for lc (absolute difference less than 1 LC).
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__is_usd_amount_approximate_match %}
Boolean indicating if invoice amount is matching for usd currency (absolute difference less than 5 USD).
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__ns_journal_entry %}
Unique id of the journal entry in netsuite.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__platform_invoice_amount_lc %}
Invoice value in local currency coming from fact_invoices.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__platform_invoice_amount_usd %}
Invoice value in usd coming from fact_invoices.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__ns_invoice_amount_lc %}
Invoice value in local currency coming from netsuite.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__ns_invoice_amount_usd %}
Invoice value in usd coming from netsuite.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__platform_invoice_abs_amount_lc %}
Invoice absolute value in local currency coming from fact_invoices.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__platform_invoice_abs_amount_usd %}
Invoice absolute value in usd coming from fact_invoices.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__ns_invoice_abs_amount_lc %}
Invoice absolute value in local currency coming from netsuite.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__ns_invoice_abs_amount_usd %}
Invoice absolute value in usd coming from netsuite.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__platform_netsuite_diff_lc %}
Difference between platform and netsuite invoice value in local currency.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__platform_netsuite_diff_usd %}
Difference between platform and netsuite invoice value in USD.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__platform_netsuite_abs_diff_lc %}
Absolute difference between platform and netsuite invoice value in local currency.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__platform_netsuite_abs_diff_usd %}
Absolute difference between platform and netsuite invoice value in USD.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__ns_transaction_date %}
Transaction date in netsuite.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__platform_invoice_issued_at %}
Issued timestamp of the invoice from fact_invoices.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__platform_invoice_paid_at %}
Paid timestamp of the invoice from fact_invoices.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__platform_invoice_issued_date %}
Issued date of the invoice from fact_invoices.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__platform_invoice_paid_date %}
Paid date of the invoice from fact_invoice.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__platform_parent_invoice_transaction_created_date %}
Transaction date of the parent invoice.
{% enddocs %}

{% docs rpt_open_invoice_reconciliation__platform_parent_invoice_transaction_created_at %}
Transaction timestamp of the parent invoice.
{% enddocs %}