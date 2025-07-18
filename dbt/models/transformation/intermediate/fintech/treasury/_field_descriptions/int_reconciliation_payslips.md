# int_reconciliation_payslips

{% docs int_reconciliation_payslips__unique_key %}
Primary key for the table and unique identifier for each payslip reconciliation record
{% enddocs %}

{% docs int_reconciliation_payslips__payslip_id %}
Identifier of the payslip in TMS
{% enddocs %}

{% docs int_reconciliation_payslips__deel_platform_id %}
Original payslip identifier from the treasury reconciliation record
{% enddocs %}

{% docs int_reconciliation_payslips__transaction_amount %}
Total transaction amount aggregated for the payslip
{% enddocs %}

{% docs int_reconciliation_payslips__transaction_amount_usd %}
Total transaction amount in USD aggregated for the payslip
{% enddocs %}

{% docs int_reconciliation_payslips__fee %}
Total fees aggregated for the payslip transactions
{% enddocs %}

{% docs int_reconciliation_payslips__count_tms_transactions %}
Number of distinct TMS transactions associated with the payslip
{% enddocs %}

{% docs int_reconciliation_payslips__count_tms_reconciliations %}
Number of distinct TMS reconciliations associated with the payslip
{% enddocs %}

{% docs int_reconciliation_payslips__deel_platform_type %}
Type of platform entity reconciled (Payslip)
{% enddocs %}

{% docs int_reconciliation_payslips__currency %}
Currency code of the transactions
{% enddocs %}

{% docs int_reconciliation_payslips__is_tms_reconciled %}
Flag indicating whether the transactions are reconciled in TMS
{% enddocs %}

{% docs int_reconciliation_payslips__has_outgoing_amount %}
Indicates if there are both incoming and outgoing transaction directions
{% enddocs %}

{% docs int_reconciliation_payslips__transaction_created_date %}
Timestamp of the earliest TMS transaction for the payslip
{% enddocs %}

{% docs int_reconciliation_payslips__financial_transaction_id_array %}
Array of financial transaction IDs associated with the payslip
{% enddocs %}

{% docs int_reconciliation_payslips__reconciliation_id_array %}
Array of reconciliation IDs associated with the payslip
{% enddocs %}

{% docs int_reconciliation_payslips__transaction_amount_array %}
Array of transaction amounts (rounded to 2 decimals) as strings
{% enddocs %}