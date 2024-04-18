# stg_deel_oauth2__webhooks

{% docs deel_oauth2__webhooks__webhook_id %}
Primary Key.
{% enddocs %}

{% docs deel_oauth2__webhooks__organization_id %}
Id of an organization.
{% enddocs %}

{% docs deel_oauth2__webhooks__signing_key %}
A sign-in key.
{% enddocs %}

{% docs deel_oauth2__webhooks__is_hidden %}
True if a webhook is hidden.
{% enddocs %}

{% docs deel_oauth2__webhooks__is_internal %}
True if a webhook was created by Deel.
{% enddocs %}

{% docs deel_oauth2__webhooks__description %}
Description of a webhook.
{% enddocs %}

{% docs deel_oauth2__webhooks__api_version %}
Version of an API.
{% enddocs %}

{% docs deel_oauth2__webhooks__url %}
URL of a webhook.
{% enddocs %}

{% docs deel_oauth2__webhooks__name %}
Name of a webhook.
{% enddocs %}

{% docs deel_oauth2__webhooks__events %}
Trigger events.
{% enddocs %}

{% docs deel_oauth2__webhooks__status %}
Status of a webhook.
{% enddocs %}

{% docs deel_oauth2__webhooks__created_at %}

{% enddocs %}

{% docs deel_oauth2__webhooks__updated_at %}

{% enddocs %}

{% docs deel_oauth2__webhooks__deleted_at %}

{% enddocs %}

{% docs deel_oauth2__webhooks___fivetran_synced %}

{% enddocs %}

{% docs deel_oauth2__webhooks___fivetran_deleted %}

{% enddocs %}


# stg_deel_oauth2__data_access_tokens_compliance

{% docs deel_oauth2__data_access_tokens_compliance__access_token_id %}
Primary Key.
{% enddocs %}

{% docs deel_oauth2__data_access_tokens_compliance__organization_id %}
Id of an organization.
{% enddocs %}

{% docs deel_oauth2__data_access_tokens_compliance__user_id %}
Id of an user.
{% enddocs %}

{% docs deel_oauth2__data_access_tokens_compliance__profile_id %}
Id of a profile.
{% enddocs %}

{% docs deel_oauth2__data_access_tokens_compliance__client_id %}
Id of a client.
{% enddocs %}

{% docs deel_oauth2__data_access_tokens_compliance__status %}
Status of a token.
{% enddocs %}

{% docs deel_oauth2__data_access_tokens_compliance__created_at %}

{% enddocs %}

{% docs deel_oauth2__data_access_tokens_compliance__updated_at %}

{% enddocs %}

{% docs deel_oauth2__data_access_tokens_compliance__deleted_at %}

{% enddocs %}

{% docs deel_oauth2__data_access_tokens_compliance___fivetran_synced %}

{% enddocs %}

{% docs deel_oauth2__data_access_tokens_compliance___fivetran_deleted %}

{% enddocs %}

# stg_deel_oauth2__data_clients_compliance

{% docs deel_oauth2__data_clients_compliance__client_id %}
Primary Key.
{% enddocs %}

{% docs deel_oauth2__data_clients_compliance__organization_id %}
Id of an organization.
{% enddocs %}

{% docs deel_oauth2__data_clients_compliance__consumer_id %}
Id of a consumer.
{% enddocs %}

{% docs deel_oauth2__data_clients_compliance__name %}
Name of a client.
{% enddocs %}

{% docs deel_oauth2__data_clients_compliance__status %}
Status of a client.
{% enddocs %}

{% docs deel_oauth2__data_clients_compliance__created_at %}

{% enddocs %}

{% docs deel_oauth2__data_clients_compliance__updated_at %}

{% enddocs %}

{% docs deel_oauth2__data_clients_compliance__deleted_at %}

{% enddocs %}

{% docs deel_oauth2__data_clients_compliance___fivetran_synced %}

{% enddocs %}

{% docs deel_oauth2__data_clients_compliance___fivetran_deleted %}

{% enddocs %}


# stg_deel_oauth2__events

{% docs stg_deel_oauth2__events %}
**Data Owner:** Kadir Senkaya, Connectivity & Fintech   
**Slack Channel ID:** C05BE04PLTF  
**DEV Owner:** Esteban Canela, API  
**Model description:**  This model returns webhook events. Webhooks are messages sent to a specific URL, allowing clients to get notified when there's a data update in Deel. For more info [here](https://developer.deel.com/docs/webhooks).
{% enddocs %}

{% docs stg_deel_oauth2__events__event_id %}
ID of the webhook event.
{% enddocs %}

{% docs stg_deel_oauth2__events__event_type_id %}
ID of the webhook event type.
{% enddocs %}

{% docs stg_deel_oauth2__events__data_json %}
JSON data taken for the webhook event.
{% enddocs %}

{% docs stg_deel_oauth2__events__data_payload %}
The payload sent to the client.
{% enddocs %}

# stg_deel_oauth2__event_types

{% docs stg_deel_oauth2__event_types %}
**Data Owner:** Kadir Senkaya, Connectivity & Fintech   
**Slack Channel ID:** C05BE04PLTF  
**DEV Owner:** Esteban Canela, API  
**Model description:**  This model returns webhook event types. For more info [here](https://developer.deel.com/docs/events).
{% enddocs %}

{% docs stg_deel_oauth2__event_types__event_type_id %}
ID of the webhook event type.
{% enddocs %}

{% docs stg_deel_oauth2__event_types__event_name %}
Name of the webhook event. e.g. `contract.created`, `contract.amended`, `timesheet.created` etc. For more info [here](https://developer.deel.com/docs/events).
{% enddocs %}

{% docs stg_deel_oauth2__event_types__event_module_name %}
Name of the webhook module.
{% enddocs %}

{% docs stg_deel_oauth2__event_types__event_module_label %}
Display name the webhook module in Deel UI.
{% enddocs %}

{% docs stg_deel_oauth2__event_types__event_description %}
Description for the webhook event.
{% enddocs %}