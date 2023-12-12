# fact_payments

{% docs fact_payments__fx_rate_usd %}
FX rate USD
{% enddocs %}

{% docs fact_payments__to_currency_amount %}
Amount in to_currency
{% enddocs %}

{% docs fact_payments__amount_usd %}
Amount in USD
{% enddocs %}

{% docs fact_payments__settlement_amount_usd %}
Settlement amount in USD
{% enddocs %}

{% docs fact_payments__first_succeeded_at %}
Timestamp for the first withdrawal notification with SUCCEEDED status corresponding to the payment ID.

For a period of time, there was no withdrawal notification for JPMorgan and Coinbase payments, in those cases the updated_at was used from the payments table.

This should have been fixed on 2023-03-09.
{% enddocs %}

{% docs fact_payments__last_succeeded_at %}
Timestamp for the most recent withdrawal notification with SUCCEEDED status corresponding to the payment ID.
{% enddocs %}

{% docs fact_payments__first_failed_at %}
Timestamp for the first withdrawal notification with FAILED status corresponding to the payment ID.

For a period of time, there was no withdrawal notification for JPMorgan and Coinbase payments, in those cases the updated_at was used from the payments table.

This should have been fixed on 2023-03-09.
{% enddocs %}

{% docs fact_payments__first_eta_at %}
Timestamp for the first withdrawal notification ETA with ETA_UPDATE or PROVIDER_DELAY notification type
{% enddocs %}

{% docs fact_payments__last_eta_at %}
Timestamp for the most recent withdrawal notification ETA with ETA_UPDATE or PROVIDER_DELAY notification type
{% enddocs %}


# int_payments_method

{% docs int_payments_method__profile_id %}
Id of profile to join on dim_profile model
{% enddocs %}


# int_payments_payment

{% docs int_payments_payment__transaction_id %}
References the transaction.id and withdrawal.internal_tx_id from public schema, or transfers.client_ref from treasury schema.
{% enddocs %}


# fact_withdrawals

{% docs fact_withdrawals__transaction_currency_with_crypto %}
Currency of the internal Deel transaction in the transaction table taking crypto into account
{% enddocs %}

{% docs fact_withdrawals__conversion_rate %}
Conversion rate for transaction currency to USD (divide)
{% enddocs %}

{% docs fact_withdrawals__custom_payment_method %}
Payment method calculating using custom logic
{% enddocs %}

{% docs fact_withdrawals__transaction_amount %}
Amount from the corresponding transaction (transaction table), multiplied by -1
{% enddocs %}

{% docs fact_withdrawals__withdrawal_amount_usd %}
Withdrawal amount in USD. Calculated by taking the transaction amount and converting to USD.
{% enddocs %}

{% docs fact_withdrawals__is_net_new_per_withdrawer_profile_id_payment_provider %}
Is the withdrawal net new (the first paid) when grouped by withdrawer_profile_id and payment_provider
{% enddocs %}

{% docs fact_withdrawals__is_net_new_per_withdrawer_profile_id_payment_provider_currency %}
Is the withdrawal net new (the first paid) when group by withdrawer_profile_id, payment provider, and currency
{% enddocs %}

{% docs fact_withdrawals__first_ever_failed_cancelled_at %}
Timestamp when the withdrawal first went into a status of cancelled or failed
{% enddocs %}

{% docs fact_withdrawals__first_ever_paid_at %}
Timestamp when the withdrawal first went into a status of paid
{% enddocs %}


# int_transactions

{% docs int_transactions__team_id %}
Coalescing of team ids from multiple sources. References public.teams.id.
{% enddocs %}


# int_client_balance_transactions

{% docs int_client_balance_transactions__amount_usd %}
Amount in USD
{% enddocs %}


# fact_withdrawal_notifications

{% docs fact_withdrawal_notifications__linked_to_withdrawal_at %}
Timestamp when withdrawal notification is first linked to a withdrawal
{% enddocs %}

{% docs fact_withdrawal_notifications__moved_to_in_progress_at %}
Timestamp when withdrawal notification is first moved to in progress status
{% enddocs %}

{% docs fact_withdrawal_notifications__moved_to_completed_at %}
Timestamp when withdrawal notification is first moved to completed status
{% enddocs %}

{% docs fact_withdrawal_notifications__first_response_time %}
First response time
{% enddocs %}

{% docs fact_withdrawal_notifications__first_completion_time %}
First completion time
{% enddocs %}

# int_deel_billing_credits_in

{% docs int_deel_billing_credits_in__actor_id %}
User id who issued selected Deel Billing Credits to client
{% enddocs %}

{% docs int_deel_billing_credits_in__balance_transaction_id %}
Unique id of issued Deel Billing Credits which links back to balance transactions table
{% enddocs %}

{% docs int_deel_billing_credits_in__organization_id %}
The id of each organization in the Deel platform
{% enddocs %}

{% docs int_deel_billing_credits_in__actor_email %}
User email who issued selected Deel Billing Credits to client
{% enddocs %}

{% docs int_deel_billing_credits_in__credit_amount %}
The amount of Deel Billing Credits issued to client 
{% enddocs %}

{% docs int_deel_billing_credits_in__csm %}
User name of the CSM agent/team
{% enddocs %}

{% docs int_deel_billing_credits_in__credit_owner %}
Person responsible for selected Deel Billing Credits issued to client 
{% enddocs %}

{% docs int_deel_billing_credits_in__detailed_payload %}
Detailed information on issued Deel Billing Credits to client
{% enddocs %}

{% docs int_deel_billing_credits_in__granted_reason %}
Reason for issuing selected Deel Billing Credits to client
{% enddocs %}

{% docs int_deel_billing_credits_in__organization_name %}
Name of each organization in the Deel platform
{% enddocs %}

{% docs int_deel_billing_credits_in__type %}
"Type of the organization. Currently we have individual, company or null"
{% enddocs %}

{% docs int_deel_billing_credits_in__created_at %}
Timestamp of when Deel Billing Credits were issued to client
{% enddocs %}
