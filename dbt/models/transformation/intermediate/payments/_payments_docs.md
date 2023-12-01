# fact_payments

{% docs fact_payments__first_succeeded_at %}
Timestamp for the first withdrawal notification with SUCCEEDED status corresponding to the payment ID.

For a period of time, there was no withdrawal notification for JPMorgan and Coinbase payments, in those cases the updated_at was used from the payments table.

This should have been fixed on 2023-03-09.
{% enddocs %}

{% docs fact_payments__first_failed_at %}
Timestamp for the first withdrawal notification with FAILED status corresponding to the payment ID.

For a period of time, there was no withdrawal notification for JPMorgan and Coinbase payments, in those cases the updated_at was used from the payments table.

This should have been fixed on 2023-03-09.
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

{% docs fact_withdrawals__is_net_new_per_withdrawer_profile_id_payment_provider %}
Is the withdrawal net new (the first paid) when grouped by withdrawer_profile_id and payment_provider
{% enddocs %}

{% docs fact_withdrawals__is_net_new_per_withdrawer_profile_id_payment_provider_currency %}
Is the withdrawal net new (the first paid) when group by withdrawer_profile_id, payment provider, and currency
{% enddocs %}


# int_transactions

{% docs int_transactions__team_id %}
Coalescing of team ids from multiple sources. References public.teams.id.
{% enddocs %}
