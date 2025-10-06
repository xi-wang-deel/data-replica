# stg_deel_oauth2__webhooks

{% docs deel_oauth2__webhooks__webhook_id %}
ID of the webhook.
{% enddocs %}

{% docs deel_oauth2__webhooks__signing_key %}
The key used to generate the HMAC header in payloads sent to the client url.
{% enddocs %}

{% docs deel_oauth2__webhooks__is_hidden %}
True if this subscription is not be shown in the Deel UI.
{% enddocs %}

{% docs deel_oauth2__webhooks__is_internal %}
True if the webhook was created by Deel.
{% enddocs %}

{% docs deel_oauth2__webhooks__webhook_description %}
Description of the webhook.
{% enddocs %}

{% docs deel_oauth2__webhooks__api_version %}
Version of the webhooks service.
{% enddocs %}

{% docs deel_oauth2__webhooks__webhook_url %}
URL to send webhook event to.
{% enddocs %}

{% docs deel_oauth2__webhooks__webhook_name %}
Name of the webhook, displayed in Deel UI.
{% enddocs %}

{% docs deel_oauth2__webhooks__webhook_events %}
Space separated list of webhooks events.
{% enddocs %}

{% docs deel_oauth2__webhooks__webhook_status %}
Status of the webhook. Can be `enabled` or `disabled`.
{% enddocs %}

{% docs stg_deel_oauth2__webhooks__webhook_type %}
Type of the webhook. Can be one of:
- `internal`: subscription URL contains deel.com, used by internal teams
- `indirect`: subscription URL contains zapier.com
- `direct`: proxy for the rest
{% enddocs %}
