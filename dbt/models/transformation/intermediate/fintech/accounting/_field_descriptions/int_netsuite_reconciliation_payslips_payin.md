# int_netsuite_reconciliation_payslips_payin

{% docs int_netsuite_reconciliation_payslips_payin__unique_key %}
Primary key for the table and unique identifier for 1 pay-in reconciliation record
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__invoice_id %}
Identifier of the platform invoice related to the pay-in
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__reconciliation_id %}
Identifier of the treasury reconciliation associated with the transaction
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__ns_journal_entry_id %}
NetSuite journal entry identifier recorded for the pay-in
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__source %}
Origin of the record indicating platform invoices or a NetSuite-only case
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__invoice_status %}
Current status of the related platform invoice
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__invoice_type %}
Type of the related platform invoice representing the nature of the funding statement
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__tms_deel_platform_type %}
Platform type assigned to the reconciliation in the treasury system
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__match_case_description %}
Categorization describing the reconciliation outcome between platform and NetSuite
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__amount_usd %}
Platform invoice amount expressed in USD
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__amount_lc %}
Platform invoice amount expressed in local currency
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__ns_amount_usd %}
NetSuite amount for the pay-in expressed in USD
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__ns_amount_lc %}
NetSuite amount for the pay-in expressed in local currency
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__diff_lc %}
Absolute difference between platform and NetSuite amounts in local currency after reconciliation logic
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__diff_usd %}
Absolute difference between platform and NetSuite amounts in USD after reconciliation logic
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__is_tms_reconciled %}
Indicates if the transaction is reconciled in the treasury system
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__is_amount_consistent %}
Indicates if amounts match within the tolerance defined for reconciliation
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__is_ns_automated_creation %}
Indicates if the NetSuite entry is created by an automated process
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__ns_transaction_date %}
NetSuite transaction date associated with the pay-in
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__ns_posting_date %}
NetSuite posting date associated with the pay-in
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__tms_transaction_at %}
Timestamp when the treasury transaction is created
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__paid_at %}
Timestamp when the payment is marked as paid
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__money_received_at %}
Timestamp when funds are received for the pay-in
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__issued_at %}
Timestamp when the related invoice is issued
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__invoice_updated_at %}
Timestamp of the latest update recorded for the related invoice
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__ns_journal_entry_id_array %}
List of NetSuite journal entry identifiers tied to the record
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__ns_external_id_prefix_array %}
List of NetSuite external ID prefixes associated with the entries
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__ns_external_id_suffix_array %}
List of NetSuite external ID suffixes associated with the entries
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__ns_reconciliation_id_array %}
List of NetSuite reconciliation identifiers related to the entries
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__ns_transaction_id_array %}
List of NetSuite transaction identifiers associated with the record
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__ns_created_by_email_array %}
List of creator emails recorded on the NetSuite entries
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__ns_posting_date_array %}
List of NetSuite posting dates from the related entries
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__ns_account_number_array %}
List of NetSuite account numbers used on the pay-in entries
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__tms_direction_array %}
List of distinct transaction directions from the treasury system for the reconciliation
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payin__tms_reconciliation_tag_array %}
List of tags assigned to the reconciliation in the treasury system
{% enddocs %}