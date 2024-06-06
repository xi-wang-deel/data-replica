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
