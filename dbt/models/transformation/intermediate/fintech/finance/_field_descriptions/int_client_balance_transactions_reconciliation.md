# int_client_balance_transactions_reconciliation

{% docs int_client_balance_transactions_reconciliation__client_balance_transaction_id %}
Unique identifier for the Client Balance transaction
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__client_balance_transaction_oid %}
Unique identifier for the balance transactions without a sequential number
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__financial_transaction_id %}
Unique identifier for the treasury financial transaction
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__item_id %}
ID of the item which the transaction belongs to:
    REFUND: 'REFUND', // public.invoice, matches REFUND_STATEMENT
    OVERPAYMENT: 'OVERPAYMENT', // public.invoice matches PAYMENT_STATEMENT
    WITHDRAWAL: 'WITHDRAWAL', // matches public.withdrawal
    PAYMENT: 'PAYMENT', // public.invoice matches PAYMENT_STATEMENT
    MANUAL_ADJUSTMENT: 'MANUAL_ADJUSTMENT', // doesnt match anything, managed by devs
    DEPOSIT_REFUND: 'DEPOSIT_REFUND', // matches public.invoice REFUND_STATEMENT
    ONE_OFF_FUNDING: 'ONE_OFF_FUNDING', // matches public.invoice, this is a funding invoice
    BALANCE_TRANSFER: 'BALANCE_TRANSFER', // matches payments.Transaction
    EOR_FUNDING_PAY_IN // matches public.invoice, this is funding statement
    EOR_FUNDING_PAY_OUT // matches public.invoice, matches payment statement
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__organization_id %}
ID of an organization; a higher level entity above Salesforce account
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__amount %}
subTotal + totalTax: sum of the hourly and service report amounts and corresponding line level taxes
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__amount_diff_lc %}
Calculate diff between client_balance_transaction_amount and join_type amount
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__amount_diff_usd %}
Calculate diff between client_balance_transaction_amount and join_type amount in USD
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__amount_usd %}
Invoice amount in USD
{% enddocs %}
        
{% docs int_client_balance_transactions_reconciliation__revenue_lc %}
Sum of revenue LC for client withdrawals
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__revenue_usd %}
Sum of revenue USD for client withdrawals
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__tms_fee_usd %}
TMS withdrawal cost
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__extra_cost_usd %}
Extra cost computed by: amount_usd (this is negative) + revenue_usd + tms_fee_usd + tms_usd_amount
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__cumulative_sum_amount_local_currency %}
Cumulative sum of the balance of a organization for a specific currency
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__cumulative_sum_amount_usd %}
Cumulative sum in USD of the balance of a organization for a specific currency
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__general_funds_local_currency %}
General funds balance of an organization for a specific currency
Includes all transaction types except: EOR_FUNDING_PAY_IN, EOR_FUNDING_PAY_OUT
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__general_funds_usd %}
General funds balance in USD of an organization
Includes all client balance transaction types except: EOR_FUNDING_PAY_IN, EOR_FUNDING_PAY_OUT
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__eor_early_invoicing_funds_local_currency %}
EOR early invoicing funds balance of an organization for a specific currency
Includes transaction types: EOR_FUNDING_PAY_IN, EOR_FUNDING_PAY_OUT
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__eor_early_invoicing_funds_usd %}
EOR early invoicing funds balance in USD of an organization
Includes transaction types: EOR_FUNDING_PAY_IN, EOR_FUNDING_PAY_OUT
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__currency %}
currency to use for invoice (contract currency)
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__idempotency_key %}
The idempotency_key column holds a unique value for each transaction, used to ensure that each transaction is performed only once
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__is_current_balance %}
Boolean flag, true if latest transaction for organization | currency
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__is_eod_balance %}
Boolean flag, true if balance is the end of day balance
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__is_amount_consistent_usd %}
Compares if client_balance_transaction matches with usd amount from join_type
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__is_paired %}
boolean, true if paired using join_type
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__is_currency_consistent %}
boolean, true if paired currency matches cb transaction currency
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__join_type %}
Explain how each client balance transaction is being joined with 
            - payments_transaction_allocations
            - fintech__margin_payin
            - tms_withdrawls
            - fintech_margin_refund_payin
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__type %}
payment or eor_deposit
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__unique_key %}
Unique primary surrogate key (client_balance_transaction_id, financial_transaction_id)
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__available_at %}
The timestamp of when a transaction is cancelled
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__created_at %}
Timestamp for financial account creation
{% enddocs %}

{% docs int_client_balance_transactions_reconciliation__is_possible_duplicated_movement %}
boolean, flag if adjusted_item_id and adjusted_type are duplicated in data model
{% enddocs %}

