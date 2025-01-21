## int_contractor_balances

{% docs int_contractor_balances__transaction_id %}
Unique key for model
{% enddocs %}

{% docs int_contractor_balances__profile_id %}
Contractor profile ID
{% enddocs %}

{% docs int_contractor_balances__email %}
Contractor email
{% enddocs %}

{% docs int_contractor_balances__admin_link_to_profile %}
Admin url link to contractor profile
{% enddocs %}

{% docs int_contractor_balances__transaction_type %}
Type of the transaction, either pay-in or pay-out
{% enddocs %}

{% docs int_contractor_balances__transaction_subtype %}
Add more granularity for the transaction type. 
Pay-out: withdrawal or deel advance
Pay-in: invoice, deel advance or deel cards
{% enddocs %}

{% docs int_contractor_balances__transaction_currency %}
Currency of the transaction
{% enddocs %}

{% docs int_contractor_balances__amount_local_currency %}
Transaction amount in local currency
{% enddocs %}

{% docs int_contractor_balances__amount_usd %}
Transaction amount in USD
{% enddocs %}

{% docs int_contractor_balances__cumulative_sum_amount_local_currency %}
Cumulative sum of the balance of a contractor profile for a specific currency
{% enddocs %}

{% docs int_contractor_balances__cumulative_sum_amount_usd %}
Cumulative sum of USD converted transactions of a contractor profile for a specific currency
{% enddocs %}

{% docs int_contractor_balances__deel_cumulative_sum_amount_local_currency %}
For deel's liability (when is_subledger = false), cumulative sum of the balance of a contractor profile for a specific currency
{% enddocs %}

{% docs int_contractor_balances__deel_cumulative_sum_amount_usd %}
For deel's liability (when is_subledger = false), Cumulative sum of USD converted transactions of a contractor profile for a specific currency
{% enddocs %}

{% docs int_contractor_balances__negative_local_currency_balance_occurrence_counter %}
Counter of the occurrences of a negative balance within a local currency so far
{% enddocs %}

{% docs int_contractor_balances__consecutively_negative_balance_in_days %}
Number of consecutive days for which the local currency balance was uninterruptedly negative
{% enddocs %}

{% docs int_contractor_balances__blocked_for_days %}
How many days since the contractor profile has been blocked
{% enddocs %}

{% docs int_contractor_balances__is_current_balance %}
Boolean flag that is true if it's the latest cumulative sum of the balance of the contractor for a particular local currency
{% enddocs %}

{% docs int_contractor_balances__is_eod_balance %}
Boolean flag if the balance is the end of day balance, in case the contractor had multiple transactions on the same day.  
{% enddocs %}

{% docs int_contractor_balances__is_subledger_transaction %}
True if the transaction created_at was after the wallet migration for the profile  
{% enddocs %}

{% docs int_contractor_balances__is_contractor_blocked %}
Blocked contractors can't access their accounts, sign contracts, add withdrawal methods etc., and they can't withdraw their funds
{% enddocs %}

{% docs int_contractor_balances__is_deel_internal %}
Boolean to flag if contractor_profile_id is internal [organization_name = 'Deel HQ']
{% enddocs %}

{% docs int_contractor_balances__has_currently_active_contract %}
Whether or not the contractor profile currently has an active contract
{% enddocs %}

{% docs int_contractor_balances__currently_active_contract_oids %}
List of contract oids pertaining to currently active contracts connected to the contractor
{% enddocs %}

{% docs int_contractor_balances__is_deel_shield %}
boolean to check if transaction is deel shield (invoice payment_method = 'internal')
{% enddocs %}

{% docs int_contractor_balances__is_early_payout_revenue %}
boolean to check if transaction is early payout revenue from fact_revenues
{% enddocs %}

{% docs int_contractor_balances__is_funding_transaction %}
boolean to check if contractor balance transaction is funding transaction 
{% enddocs %}

{% docs int_contractor_balances__is_deel_advance %}
boolean to check if transaction is deel_advance (pay-in or pay-out) 
{% enddocs %}

{% docs int_contractor_balances__is_payout_client_refund %}
boolean to check if transaction is paired with refund transaction invoice
{% enddocs %}

{% docs int_contractor_balances__is_paired_margin_model %}
boolean to check if transaction is paired with margin model
{% enddocs %}

{% docs int_contractor_balances__is_payin_contractor_refund %}
boolean to check if transaction is paired with a refund transaction.
Tracking cases where it's a cross border refund from contractor withdrawal
{% enddocs %}

{% docs int_contractor_balances__is_paired_transaction %}
boolean to check if transaction is_deel_shield or is_early_payout_revenue or is_funding_transaction or is_deel_advance or is_paired_margin_model
{% enddocs %}

{% docs int_contractor_balances__is_amount_consistent %}
boolean to check if amount is consistent. 
It can compare amounts for: margin models, deel cards (TMS amount), and deel advance.
{% enddocs %}

{% docs int_contractor_balances__created_at %}
Timestamp when the transaction was created
{% enddocs %}

{% docs int_contractor_balances__paid_at %}
Timestamp of contractors balance money movement. 
Pay-in: transaction created_at
Pay-out withdrawal: Withdrawal paid_at.
{% enddocs %}

{% docs int_contractor_balances__profile_blocked_at %}
Timestamp when the contractor profile was blocked
{% enddocs %}

{% docs int_contractor_balances___fivetran_synced %}
Timestamp of when the record was synced via Fivetran, from int_transactions
{% enddocs %}