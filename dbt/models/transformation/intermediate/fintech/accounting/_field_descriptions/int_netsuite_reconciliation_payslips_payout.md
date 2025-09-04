int_netsuite_reconciliation_payslips_payout

{% docs int_netsuite_reconciliation_payslips_payout__unique_key %}
Primary key for the table and unique identifier for 1 payout reconciliation record
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__payslip_id %}
Identifier of the payslip associated with the payout
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__payout_package_id %}
Identifier of the payout package grouped under the payout
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__reconciliation_id %}
Identifier of the treasury reconciliation linked to the payout
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__ns_journal_entry_id %}
NetSuite journal entry identifier recorded for the payout
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__source %}
Origin of the record indicating whether it comes from payslip match, reconciliation match or liabilities aggregation
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__payslip_match_case_description %}
Match category inherited from the finance payslip model describing the original payslip reconciliation outcome
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__tms_deel_platform_type %}
Platform type assigned to the reconciliation in the treasury system
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__match_case_description %}
Categorization describing the reconciliation outcome between platform records and NetSuite
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__amount_usd %}
Platform payout amount expressed in USD after business logic selection
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__amount_lc %}
Platform payout amount expressed in local currency after business logic selection
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__ns_amount_usd %}
NetSuite amount for the payout expressed in USD
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__ns_amount_lc %}
NetSuite amount for the payout expressed in local currency
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__diff_lc %}
Absolute difference between platform and NetSuite amounts in local currency after reconciliation logic
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__diff_usd %}
Absolute difference between platform and NetSuite amounts in USD after reconciliation logic
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__is_tms_reconciled %}
Indicates if the payout is reconciled in the treasury system
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__is_amount_consistent %}
Indicates if amounts match within the defined tolerance for reconciliation
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__is_ns_automated_creation %}
Indicates if the NetSuite entry is created by an automated process
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__is_duplicate_payslip %}
Flags if the payslip is detected as a duplicate
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__is_payroll_test %}
Flags if the payslip is marked as a payroll test
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__is_payslip_with_payroll_test %}
Flags if the payslip is linked to any payroll test scenario
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__ns_transaction_date %}
NetSuite transaction date associated with the payout
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__ns_posting_date %}
NetSuite posting date associated with the payout
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__payslip_published_at %}
Timestamp when the payslip is published in the platform
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__tms_transaction_created_date %}
Timestamp when the treasury transaction is created
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__ns_journal_entry_id_array %}
List of NetSuite journal entry identifiers tied to the record
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__ns_external_id_prefix_array %}
List of NetSuite external ID prefixes associated with the entries
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__ns_external_id_suffix_array %}
List of NetSuite external ID suffixes associated with the entries
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__ns_reconciliation_id_array %}
List of NetSuite reconciliation identifiers related to the entries
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__ns_transaction_id_array %}
List of NetSuite transaction identifiers associated with the record
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__ns_payslip_id_array %}
List of payslip identifiers captured from NetSuite entries
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__ns_created_by_email_array %}
List of creator emails recorded on the NetSuite entries
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__ns_posting_date_array %}
List of NetSuite posting dates from the related entries
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__ns_account_number_array %}
List of NetSuite account numbers used on the payout entries
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__tms_direction_array %}
List of distinct transaction directions from the treasury system for the reconciliation
{% enddocs %}

{% docs int_netsuite_reconciliation_payslips_payout__tms_reconciliation_tag_array %}
List of tags assigned to the reconciliation in the treasury system
{% enddocs %}