# int_invoice_payments_allocation

{% docs int_invoice_payments_allocation__deel_platform_id %}
Unique identifier to link to an admin event
{% enddocs %}

{% docs int_invoice_payments_allocation__financial_account_id %}
Unique identifier of each TMS financial account
{% enddocs %}

{% docs int_invoice_payments_allocation__financial_transaction_id %}
Unique identifier of each TMS financial transaction
{% enddocs %}

{% docs int_invoice_payments_allocation__invoice_id %}
Foreign key. References public.invoice.id
{% enddocs %}

{% docs int_invoice_payments_allocation__payments_transaction_allocations_id %}
Unique id for payments_transaction_allocations_id
{% enddocs %}

{% docs int_invoice_payments_allocation__netsuite_journal_entry_id %}
Unique identifier to link to an Netsuite Migration ID
{% enddocs %}

{% docs int_invoice_payments_allocation__payments_transaction_id %}
Foreign key. References public.transaction.id
{% enddocs %}

{% docs int_invoice_payments_allocation__reconciliation_id %}
Unique identifier of each TMS Reconciliation
{% enddocs %}

{% docs int_invoice_payments_allocation__allocated_to_balance %}
Amount in local currency allocated to the client balance
Uses the client_balance_transactions to capture the amount
{% enddocs %}

{% docs int_invoice_payments_allocation__allocated_amount %}
Amount in LC that the payments_transaction_id paid for each invoice_id
    One payment_transaction_id can pay a percentage or the full invoice amount
    One invoice can be paid by many payment_transaction_id
{% enddocs %}

{% docs int_invoice_payments_allocation__allocated_amount_usd %}
Amount in USD that the payments_transaction_id paid for each invoice_id
    One payment_transaction_id can pay a percentage or the full invoice amount
    One invoice can be paid by many payment_transaction_id
{% enddocs %}

{% docs int_invoice_payments_allocation__resource_type %}
from payments_transaction_allocations, describes the source: MANUAL_REFUND, CLIENT_BALANCE,PAYMENT_STATEMENT 
{% enddocs %}

{% docs int_invoice_payments_allocation__deel_platform_type %}
Describes the treasury transaction admin event type
{% enddocs %}

{% docs int_invoice_payments_allocation__direction %}
Financial transaction direction (INCOMING or OUTGOING)
{% enddocs %}

{% docs int_invoice_payments_allocation__financial_account_currency %}
TMS financial account currency
{% enddocs %}

{% docs int_invoice_payments_allocation__financial_account_name %}
TMS financial account name
{% enddocs %}

{% docs int_invoice_payments_allocation__payment_transaction_type %}
If payment transaction is different from the invoice relationship:
- many-to-many or many-to-one: InvoicePaymentTransaction
- one-to-one: Invoice
{% enddocs %}

{% docs int_invoice_payments_allocation__ipt_join_type %}
Identify how the IPT is joined with tms:
- Using deel_platform_type = 'InvoicePaymentTransaction', will use IPT 
- Using deel_platform_type = 'Invoice', it can use invoice_id or IPT
{% enddocs %}

{% docs int_invoice_payments_allocation__status %}
missing_treasury_amount: wasn't able to join with the treasury transaction
no_issues_allocation_amount: no issues, amount to be allocated is positive
issues_with_allocation_amount: issues, amount to be allocated is negative (it's allocated in the platform more than there is in TMS)
{% enddocs %}

{% docs int_invoice_payments_allocation__tms_amount %}
Financial Transaction amount in LC
{% enddocs %}

{% docs int_invoice_payments_allocation__tms_fee %}
Financial Transaction fee in LC
{% enddocs %}

{% docs int_invoice_payments_allocation__tms_provider %}
Financial Transaction payment provider
{% enddocs %}

{% docs int_invoice_payments_allocation__tms_usd_amount %}
Financial Transaction amount in USD
{% enddocs %}

{% docs int_invoice_payments_allocation__tms_usd_fee %}
Financial Transaction fee in USD
{% enddocs %}

{% docs int_invoice_payments_allocation__reserved_funds_for_invoice %}
Amount from allocation tool when resource_type = 'RESERVED_FUNDS'
{% enddocs %}

{% docs int_invoice_payments_allocation__to_be_allocated_amount %}
Difference between (TMS Amount + TMS fee) - total_allocated_amount
{% enddocs %}

{% docs int_invoice_payments_allocation__total_allocated_to_invoices_amount %}
Sum of the allocated amount per payments_transaction_id
{% enddocs %}

{% docs int_invoice_payments_allocation__total_allocated_amount %}
Sum of total_allocated_to_invoices_amount + allocated_to_balance
{% enddocs %}

{% docs int_invoice_payments_allocation__unique_key %}
Surrogate key generated using invoice_payments_transaction_id and financial_transaction_id
{% enddocs %}

{% docs int_invoice_payments_allocation__is_duplicated_ipt %}
Boolean, true if count of invoice_payments_transaction_id > 1
{% enddocs %}

{% docs int_invoice_payments_allocation__is_financial_transaction_duplicated %}
Boolean, true if the count of financial_transaction_id > 1
If true, this typically indicates an error in the TMS reconciliation process
{% enddocs %}

{% docs int_invoice_payments_allocation__is_automatically_reconciled %}
Boolean, true if the payment transaction for that invoice was automatically reconciled (not manually by payment ops)
{% enddocs %}

{% docs int_invoice_payments_allocation__created_at %}
Payment transactions created at
{% enddocs %}

{% docs int_invoice_payments_allocation__tms_created_at %}
Financial transaction created at
{% enddocs %}

{% docs int_invoice_payments_allocation__tms_reconciled_at %}
Financial reconcilation created at
{% enddocs %}

{% docs int_invoice_payments_allocation__refunded_amount %}
Refunded amount associated with invoice payments allocation.
{% enddocs %}

{% docs int_invoice_payments_allocation__organization_id %}
Unique identifier for the organization associated with the invoice payment allocation.
{% enddocs %}

{% docs int_invoice_payments_allocation__external_resource_id %}
External ressource id
{% enddocs %}

{% docs int_invoice_payments_allocation__count_invoices_allocated %}
Number of invoices allocated for a given transaction
{% enddocs %}

{% docs int_invoice_payments_allocation__reason %}
Allocation reason
{% enddocs %}

{% docs int_invoice_payments_allocation__note %}
Note from the allocation
{% enddocs %}

{% docs int_invoice_payments_allocation__invoice_ref %}
Ref from the invoice
{% enddocs %}

{% docs int_invoice_payments_allocation__is_paygroup_invoice %}
Indicates if it's a paygroup invoice
{% enddocs %}
