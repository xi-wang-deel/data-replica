
# fact_withdrawals

{% docs fact_withdrawals__last_payin_organization_id %}
Organization ID of the last organization who did a payment to the contractor previous to the withdrawal
{% enddocs %}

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

{% docs fact_withdrawals__is_delayed %}
True if there's at least one PROVIDER_DELAY notification, False otherwise 
{% enddocs %}

{% docs fact_withdrawals__first_ever_failed_cancelled_at %}
Timestamp when the withdrawal first went into a status of cancelled or failed
{% enddocs %}

{% docs fact_withdrawals__first_ever_paid_at %}
Timestamp when the withdrawal first went into a status of paid
{% enddocs %}
