# base_zendesk_support_deel__tickets_field_history

{% docs base_zendesk_support_deel_tickets_field_history__tickets_field_history_unique_id %} 
Unique Identifier of the model; created from ticket_id, field_name, field_updated_at
{% enddocs %}

{% docs base_zendesk_support_deel_tickets_field_history__field_name %} 
Name of the field that has changed. Created by coalescing the "field name" and "custom field title"
{% enddocs %}

{% docs base_zendesk_support_deel_tickets_field_history__field_value_raw %} 
Raw value of the field that that has been updated. This is often the ID of the field that needs to be joined to another table in order to make it readable.
{% enddocs %}

{% docs base_zendesk_support_deel_tickets_field_history__field_value %} 
Readable value of the field that has been updated. Created by coalescing the "group name" and "field option name", "user name" and "field history value". This is the field that should be used most downstream.
{% enddocs %}

{% docs base_zendesk_support_deel_tickets_field_history__updated_by_user_name %} 
Name of the user that has triggered the update. Linked by "user id"
{% enddocs %}

{% docs base_zendesk_support_deel_tickets_field_history__updated_by_user_role %} 
Role of the user that has triggered the update. Linked by "user id"
{% enddocs %}

{% docs base_zendesk_support_deel_tickets_field_history__field_name_raw %} 
Raw name of the field that has changed. This might be an ID field.
{% enddocs %}

{% docs base_zendesk_support_deel_tickets_field_history__is_updated_by_automation_user %} 
Boolean to indicate if the field change was updated by a user that is flagged as an "automation user" this is .
{% enddocs %}

{% docs base_zendesk_support_deel_tickets_field_history__build_source %} 
Indicates if build is from incremental run or from full refresh run
{% enddocs %}
