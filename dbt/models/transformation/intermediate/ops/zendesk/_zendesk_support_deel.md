
# base__zendesk_support_deel__tickets_field_history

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

# int_zendesk_support_deel__events_history
{% docs int_zendesk_support_deel_events_history__event_assigned_agent_id %} 
Unique Identifier of the ZD agent assigned to the ticket at the event starting time.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_history_unique_id %} 
Unique Identifier of the model. Created from ticket_id, event_category, event_started_at
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_category %} 
Type of event being tracked; one of "status", "assign", "handling"
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_starting_name %} 
Name of the event that is being tracked; one of "status", "assign". In most cases this is the same as "event category", however for handling events, this field indicates the type of event update (status or assignee)
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_ending_name %} 
Name of the following event; one of "status", "assign". In most cases this is the same as the "event category", however for handling events, this field indicates the type of update on the following event (status or assignee)
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_starting_value_name %} 
Readable value of the event update; this is either the name of the new assignee or the new status of the ticket, depending on the category of the event.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_ending_value_name %} 
Readable value of the following event's update; this is either the name of the following assignee or the following status of the ticket, depending on the category of the event.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_starting_value_raw %} 
Raw value of the event update; this is either the ID of the new assignee or the new status of the ticket, depending on the category of the event.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_ending_value_raw %} 
Raw value of the following event's update; this is either the ID of the following assignee or the following status of the ticket, depending on the category of the event.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_assigned_group %} 
Name of the group assigned to the ticket at the time the event started
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_assigned_group_category %} 
Category of the group assigned to the ticket at the time the event started
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_status %} 
Status of the ticket at the time the event started
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_category_activity_rank %} 
Indicates the position of this event activity in ascending order from the starting event to the ending event
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__is_event_category_first_activity %} 
Boolean to indicate whether this is the first activity in this event category on the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__is_event_category_last_activity %} 
Boolean to indicate whether this is the last activity in this event category on the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__is_agent_ooo %} 
Boolean to indicate whether the 'agent ooo' tag was added to the ticket at the time of the event
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_started_at %} 
Timestamp of the event starting ie. when the field change was made
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_ended_at %} 
Timestamp of the event ending ie. when the following field change was made
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__agent_response_at %} 
Timestamp of the first response to the ticket (ie. a comment was left) by an agent after the event started
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__end_user_response_at %} 
Timestamp of the first response to the ticket (ie. a comment was left) by an end user after the event started
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_duration_in_seconds %} 
Number of seconds between "event started at" and "event ended at"
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__agent_response_time_in_seconds %} 
Number of seconds between "event started at" and "agent response at"
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__is_cx_volume %} 
Indicates if a 'reopening' of a ticket should be counted in cx volume metrics. For L1 and L2 Support groups, this is true in the following cases:
- when the ticket is first_opened
- reopenings from 'solved' by admin/agent where the user is not JIRA (specified IDs are JIRA users)
- reopenings by end-user or when no user is recorded AND end user left a comment after the reopening
- reopenings by Jira automations/users
Other cases will default to 'false'
{% enddocs %}

# int_zendesk_support_deel__tickets_field_history_rf
{% docs int_zendesk_support_deel_tickets_field_history__assigned_group_id %} 
Unique Identifier of the group assigned to the ticket at the time of the field update.
{% enddocs %}

{% docs int_zendesk_support_deel_tickets_field_history__assigned_group_name %} 
Name of the group assigned to the ticket at the time of the field update.
{% enddocs %}

{% docs int_zendesk_support_deel_tickets_field_history__assigned_group_category %} 
Category of the group assigned to the ticket at the time of the field update.
{% enddocs %}

{% docs int_zendesk_support_deel_tickets_field_history__assigned_user_id %} 
Unique Identifier of the user assigned to the ticket at the time of the field update.
{% enddocs %}

{% docs int_zendesk_support_deel_tickets_field_history__assigned_user_name %} 
Name of the user assigned to the ticket at the time of the field update.
{% enddocs %}

{% docs int_zendesk_support_deel_tickets_field_history__ticket_status %} 
Status of the ticket at the time of the field update.
{% enddocs %}