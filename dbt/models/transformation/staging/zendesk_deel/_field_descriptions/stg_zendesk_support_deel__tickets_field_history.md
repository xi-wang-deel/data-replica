# stg_zendesk_support_deel__tickets_field_history

## IDs

{% docs stg_zendesk_support_deel__tickets_field_history__unique_key %}
Model Primary Key (ticket id, field name, updated at)
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_field_history__ticket_id %}
Unique identifier for Ticket (VARCHAR)
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_field_history__user_id %}
Unique identifier of the user that triggered the change
{% enddocs %}

## Strings

{% docs stg_zendesk_support_deel__tickets_field_history__field_name %}
Shows the name for the updated field
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_field_history__value %}
Description for Value (VARCHAR)
{% enddocs %}

## Boolean

{% docs stg_zendesk_support_deel__tickets_field_history__is_update_active %}
True if update is still active
{% enddocs %}

## Timestamps

{% docs stg_zendesk_support_deel__tickets_field_history__updated %}
Timestamp for the moment the update happened
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_field_history___fivetran_synced %}
Timestamp for the moment the fivetran sync happened
{% enddocs %}

{% docs stg_zendesk_support_deel__tickets_field_history__synced_at %}
Timestamp for the moment the sync happened
{% enddocs %}