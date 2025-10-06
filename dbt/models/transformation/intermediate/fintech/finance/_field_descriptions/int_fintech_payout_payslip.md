# int_fintech_payout_payslip

{% docs int_fintech_payout_payslip__unique_key %}
Surrogate key for the reconciliation record at the payslip level
{% enddocs %}

{% docs int_fintech_payout_payslip__request_id %}
Identifier for the payment request associated with the payout
{% enddocs %}

{% docs int_fintech_payout_payslip__legal_entity_id %}
Identifier for the legal entity funding the payout
{% enddocs %}

{% docs int_fintech_payout_payslip__payroll_event_id %}
Identifier for the payroll event tied to the payslip
{% enddocs %}

{% docs int_fintech_payout_payslip__beneficiary_profile_id %}
Identifier for the beneficiary profile receiving the payout
{% enddocs %}

{% docs int_fintech_payout_payslip__payout_package_id %}
Identifier for the payout package grouping multiple payslips
{% enddocs %}

{% docs int_fintech_payout_payslip__payslip_id %}
Identifier for the payslip issued
{% enddocs %}

{% docs int_fintech_payout_payslip__contract_id %}
Identifier for the contract associated with the payslip
{% enddocs %}

{% docs int_fintech_payout_payslip__contract_oid %}
Identifier for the contract
{% enddocs %}

{% docs int_fintech_payout_payslip__deel_platform_id %}
Platform transaction identifier from the treasury management system
{% enddocs %}

{% docs int_fintech_payout_payslip__payroll_event_external_id %}
External identifier for the payroll event in the source system
{% enddocs %}

{% docs int_fintech_payout_payslip__debtor_provider %}
Payment provider debited for the payout
{% enddocs %}

{% docs int_fintech_payout_payslip__payslip_publishing_status %}
Current publishing status of the payslip
{% enddocs %}

{% docs int_fintech_payout_payslip__beneficiary_name %}
Name of the payout beneficiary
{% enddocs %}

{% docs int_fintech_payout_payslip__purpose_code %}
Code indicating the purpose of the payout
{% enddocs %}

{% docs int_fintech_payout_payslip__product %}
Product type associated with the payout
{% enddocs %}

{% docs int_fintech_payout_payslip__status %}
Current status of the payment request
{% enddocs %}

{% docs int_fintech_payout_payslip__employment_country %}
Country where the beneficiary is employed
{% enddocs %}

{% docs int_fintech_payout_payslip__currency %}
Currency code of the payout amount
{% enddocs %}

{% docs int_fintech_payout_payslip__payout_type %}
Type of payout (e.g., salary, offcycle)
{% enddocs %}

{% docs int_fintech_payout_payslip__payer %}
Entity responsible for making the payout
{% enddocs %}

{% docs int_fintech_payout_payslip__payslip_status %}
Current status of the payslip in the payroll workflow
{% enddocs %}

{% docs int_fintech_payout_payslip__tms_currency %}
Currency code of TMS transaction
{% enddocs %}

{% docs int_fintech_payout_payslip__match_case_description %}
Description of the matching case between payout and TMS transaction
{% enddocs %}

{% docs int_fintech_payout_payslip__payout_package_amount %}
Local currency amount in the payout package
{% enddocs %}

{% docs int_fintech_payout_payslip__payout_package_amount_usd %}
USD equivalent of the payout package amount
{% enddocs %}

{% docs int_fintech_payout_payslip__payslip_net_pay_lc %}
Net pay amount on the payslip in local currency
{% enddocs %}

{% docs int_fintech_payout_payslip__payslip_net_pay_usd %}
USD equivalent of the payslip net pay
{% enddocs %}

{% docs int_fintech_payout_payslip__tms_amount %}
Local currency amount of the TMS transaction
{% enddocs %}

{% docs int_fintech_payout_payslip__tms_amount_usd %}
USD equivalent of the TMS transaction amount
{% enddocs %}

{% docs int_fintech_payout_payslip__tms_fee %}
Local currency fee applied by the TMS
{% enddocs %}

{% docs int_fintech_payout_payslip__tms_fee_usd %}
USD equivalent of the TMS fee
{% enddocs %}

{% docs int_fintech_payout_payslip__unpaid_amount_lc %}
Difference between payslip net pay and TMS amount in local currency
{% enddocs %}

{% docs int_fintech_payout_payslip__unpaid_amount_usd %}
Difference between payslip net pay and TMS amount in USD
{% enddocs %}

{% docs int_fintech_payout_payslip__package_unpaid_amount_lc %}
Difference between payout package amount and TMS amount in local currency
{% enddocs %}

{% docs int_fintech_payout_payslip__package_unpaid_amount_usd %}
Difference between payout package amount and TMS amount in USD
{% enddocs %}

{% docs int_fintech_payout_payslip__count_tms_transactions %}
Number of treasury management system transactions aggregated
{% enddocs %}

{% docs int_fintech_payout_payslip__days_cycle_end_tms_transaction %}
Number of days between payslip cycle end and TMS transaction created at 
{% enddocs %}

{% docs int_fintech_payout_payslip__is_amount_consistent %}
Flag indicating if the amount consistency check passes
{% enddocs %}

{% docs int_fintech_payout_payslip__has_platform_tms_join %}
Flag indicating if the platform record successfully joined to a TMS transaction
{% enddocs %}

{% docs int_fintech_payout_payslip__has_multiple_payslips_same_cycle %}
Flag indicating if the there are more than one payslip for the same cycle (payroll_event_external_id, contract_oid, payroll_event_type)
{% enddocs %}

{% docs int_fintech_payout_payslip__is_dry_run %}
Flag indicating if the payment request was a dry run
{% enddocs %}

{% docs int_fintech_payout_payslip__is_tms_reconciled %}
Flag indicating if the treasury transaction is marked as reconciled
{% enddocs %}

{% docs int_fintech_payout_payslip__is_payroll_test %}
Flag indicating if the record is a payroll test case
{% enddocs %}

{% docs int_fintech_payout_payslip__is_duplicate_payslip %}
Flag indicating if multiple records exist for the same payslip
{% enddocs %}

{% docs int_fintech_payout_payslip__is_payslip_with_payroll_test %}
Flag indicating if the payslip includes any payroll test entries
{% enddocs %}

{% docs int_fintech_payout_payslip__is_external_debtor_provider %}
Flag indicating if the debtor provider is external to the platform
{% enddocs %}

{% docs int_fintech_payout_payslip__has_tms_valid_payslip_id %}
Flag indicating if the TMS payslip ID exists in published payslips
{% enddocs %}

{% docs int_fintech_payout_payslip__is_payslip_amount_consistent %}
Flag indicating if the payslip amount consistency check passes
{% enddocs %}

{% docs int_fintech_payout_payslip__is_package_amount_consistent %}
Flag indicating if the payout package amount consistency check passes
{% enddocs %}

{% docs int_fintech_payout_payslip__payslip_published_at %}
Timestamp when the payslip was published
{% enddocs %}

{% docs int_fintech_payout_payslip__tms_transaction_created_date %}
Timestamp when the TMS transaction was created
{% enddocs %}

{% docs int_fintech_payout_payslip__payroll_cycle_start %}
Start date of the payroll cycle
{% enddocs %}

{% docs int_fintech_payout_payslip__payroll_cycle_end %}
End date of the payroll cycle
{% enddocs %}

{% docs int_fintech_payout_payslip__tms_amount_array %}
Array of individual TMS transaction amounts
{% enddocs %}

{% docs int_fintech_payout_payslip__financial_transaction_id_array %}
Array of individual TMS transaction identifiers
{% enddocs %}

{% docs int_fintech_payout_payslip__reconciliation_id_array %}
Array of reconciliation identifiers for the TMS transactions
{% enddocs %}

{% docs int_fintech_payout_payslip__possible_payslip_id_array %}
Array of candidate payslip IDs for misallocated transactions
{% enddocs %}

{% docs int_fintech_payout_payslip__possible_reconciliation_id_array %}
Array of candidate reconciliation identifier arrays for misallocations
{% enddocs %}

{% docs int_fintech_payout_payslip__payslip_id_same_cycle_array %}
payslip_ids when has_multiple_payslips_same_cycle = true
{% enddocs %}
