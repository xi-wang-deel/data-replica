# stg_deel_public__payment_provider_webhooks

{% docs stg_deel_public__payment_provider_webhooks__payment_provider_webhook_id %}
Unique key
{% enddocs %}

{% docs stg_deel_public__payment_provider_webhooks__provider %}
the provider that sent the webhook
{% enddocs %}

{% docs stg_deel_public__payment_provider_webhooks__idempotency_key %}
unique identifier of the webhook in the external provider, it can be a single id if the provider webhooks sends only an object or a combination of ids like webhook_id:event_id if the provider sends multiple events
{% enddocs %}

{% docs stg_deel_public__payment_provider_webhooks__invoice_id %}
alphanumeric id of invoice related to this webhook
{% enddocs %}

{% docs stg_deel_public__payment_provider_webhooks__rejection_reason %}
reason why this webhook failed to be successfully processed
{% enddocs %}

{% docs stg_deel_public__payment_provider_webhooks__processed_at %}
when this webhook has been processed
{% enddocs %}
{% enddocs %}

{% docs stg_deel_public__payment_provider_webhooks__payload %}
payload received
{% enddocs %}

{% docs stg_deel_public__payment_provider_webhooks__payload_type %}
payload type, extracted from the payload json
{% enddocs %}

{% docs stg_deel_public__payment_provider_webhooks__failure_description %}
payload failure description, extracted from the payload json
{% enddocs %}

{% docs stg_deel_public__payment_provider_webhooks__failure_code %}
payload failure code, extracted from the payload json
{% enddocs %}

{% docs stg_deel_public__payment_provider_webhooks__payload_action %}
payload action, extracted from the payload json
{% enddocs %}