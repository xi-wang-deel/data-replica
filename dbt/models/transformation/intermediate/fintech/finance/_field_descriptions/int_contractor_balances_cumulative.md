## int_contractor_balances_cumulative

{% docs int_contractor_balances_cumulative__transaction_id %}
Unique key for model
{% enddocs %}

{% docs int_contractor_balances_cumulative__profile_id %}
Contractor profile ID
{% enddocs %}

{% docs int_contractor_balances_cumulative__email %}
Contractor email
{% enddocs %}

{% docs int_contractor_balances_cumulative__admin_link_to_profile %}
Admin url link to contractor profile
{% enddocs %}

{% docs int_contractor_balances_cumulative__transaction_type %}
Type of the transaction, either pay-in or pay-out
{% enddocs %}

{% docs int_contractor_balances_cumulative__transaction_currency %}
Currency of the transaction
{% enddocs %}

{% docs int_contractor_balances_cumulative__contract_contractor_type %}
Identifies if the contract has both profile and contract as IC
{% enddocs %}

{% docs int_contractor_balances_cumulative__amount_local_currency %}
Transaction amount in local currency
{% enddocs %}

{% docs int_contractor_balances_cumulative__amount_usd %}
Transaction amount in USD
{% enddocs %}

{% docs int_contractor_balances_cumulative__cumulative_sum_amount_local_currency %}
Cumulative sum of the balance of a contractor profile for a specific currency
{% enddocs %}

{% docs int_contractor_balances_cumulative__cumulative_sum_amount_usd %}
Cumulative sum of USD converted transactions of a contractor profile for a specific currency
{% enddocs %}

{% docs int_contractor_balances_cumulative__deel_cumulative_sum_amount_local_currency %}
For deel's liability (when is_subledger = false), cumulative sum of the balance of a contractor profile for a specific currency
{% enddocs %}

{% docs int_contractor_balances_cumulative__deel_cumulative_sum_amount_usd %}
For deel's liability (when is_subledger = false), Cumulative sum of USD converted transactions of a contractor profile for a specific currency
{% enddocs %}

{% docs int_contractor_balances_cumulative__negative_local_currency_balance_occurrence_counter %}
Counter of the occurrences of a negative balance within a local currency so far
{% enddocs %}

{% docs int_contractor_balances_cumulative__consecutively_negative_balance_in_days %}
Number of consecutive days for which the local currency balance was uninterruptedly negative
{% enddocs %}

{% docs int_contractor_balances_cumulative__blocked_for_days %}
How many days since the contractor profile has been blocked
{% enddocs %}

{% docs int_contractor_balances_cumulative__is_current_balance %}
Boolean flag that is true if it's the latest cumulative sum of the balance of the contractor for a particular local currency
{% enddocs %}

{% docs int_contractor_balances_cumulative__is_eod_balance %}
Boolean flag if the balance is the end of day balance, in case the contractor had multiple transactions on the same day.  
{% enddocs %}

{% docs int_contractor_balances_cumulative__is_subledger_transaction %}
True if the transaction created_at was after the wallet migration for the profile  
{% enddocs %}

{% docs int_contractor_balances_cumulative__is_contractor_blocked %}
Blocked contractors can't access their accounts, sign contracts, add withdrawal methods etc., and they can't withdraw their funds
{% enddocs %}

{% docs int_contractor_balances_cumulative__is_deel_internal %}
Boolean to flag if contractor_profile_id is internal [organization_name = 'Deel HQ']
{% enddocs %}

{% docs int_contractor_balances_cumulative__has_currently_active_contract %}
Whether or not the contractor profile currently has an active contract
{% enddocs %}

{% docs int_contractor_balances_cumulative__currently_active_contract_oids %}
List of contract oids pertaining to currently active contracts connected to the contractor
{% enddocs %}

{% docs int_contractor_balances_cumulative__created_at %}
Timestamp when the transaction was created
{% enddocs %}

{% docs int_contractor_balances_cumulative__paid_at %}
Timestamp of contractors balance money movement. 
Pay-in: transaction created_at
Pay-out withdrawal: Withdrawal paid_at.
{% enddocs %}

{% docs int_contractor_balances_cumulative__profile_blocked_at %}
Timestamp when the contractor profile was blocked
{% enddocs %}

{% docs int_contractor_balances_cumulative___fivetran_synced %}
Timestamp of when the record was synced via Fivetran, from int_transactions
{% enddocs %}