# int_zendesk_support_deel__events_history

## IDs

{% docs int_zendesk_support_deel_events_history__event_history_unique_id %} 
Unique Identifier of the model. Created from ticket_id, event_category, event_started_at
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_assigned_agent_id %} 
Unique Identifier of the ZD agent assigned to the ticket at the event starting time.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_assigned_group_id %} 
Unique Identifier of the ZD group assigned to the ticket at the event starting time.
{% enddocs %}

## Strings

{% docs int_zendesk_support_deel_events_history__event_category %} 
Type of event being tracked; one of "status", "assign", "handling"
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_starting_name %} 
Name of the event that is being tracked; one of "status", "assign". In most cases this is the same as "event category", however for handling events, this field indicates the type of event update (status or assignee)
For movement events (escalation, transfer, deescalation etc) this is the level that the ticket started in combined with the tool (zendesk or jira).
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_ending_name %} 
Name of the following event; one of "status", "assign". In most cases this is the same as the "event category", however for handling events, this field indicates the type of update on the following event (status or assignee).
For movement events (escalation, transfer, deescalation etc) this is the level that the ticket ended in combined with the tool (zendesk or jira).
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_starting_value_name %} 
Readable value of the event update; this is either the name of the new assignee or the new status of the ticket, depending on the category of the event.
For movement events (escalation, transfer, deescalation etc) this is the group that the ticket started in.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_ending_value_name %} 
Readable value of the following event's update; this is either the name of the following assignee or the following status of the ticket, depending on the category of the event.
For movement events (escalation, transfer, deescalation etc) this is the group that the ticket ended in.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_starting_value_raw %} 
Raw value of the event update; this is either the ID of the new assignee or the new status of the ticket, depending on the category of the event.
For movement events (escalation, transfer, deescalation etc) this is the ticket that the ticket started in.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_ending_value_raw %} 
Raw value of the following event's update; this is either the ID of the following assignee or the following status of the ticket, depending on the category of the event.
For movement events (escalation, transfer, deescalation etc) this is the ticket or jira issue that the ticket started in.
{% enddocs %}


{% docs int_zendesk_support_deel_events_history__event_assigned_group %} 
Name of the group assigned to the ticket at the time the event started
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_assigned_group_category %} 
Category of the group assigned to the ticket at the time the event started
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_assigned_group_subcategory %} 
Subategory of the group assigned to the ticket at the time the event started
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_status %} 
Status of the ticket at the time the event started
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__cx_volume_type %} 
Indicates the type of CX volume. This is only filled if is_cx_volume is true, so the same conditions apply.
The volume events are then categorised into the following
- new: when the ticket is first opened
- opened_from_hold: when the ticket has been reopened from hold
- reopened_by_end_user: when the user who reopened the ticket is an end user
- opened_by_agent: when the user who reopened the ticket is an agent
- opened_by_jira: when the user who reopened the ticket is Automation for JIRA, JIRA Admin, Deel Support
- reopened_ai_thank_you: when the ai-thank-you tag is added as the ticket is moved to open

Only volume types that start with 'reopened' are considered as actual reopenings, as these were by end users.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__cx_productivity_type %}
The category of the event based on **customer experience (CX) productivity metrics**.  
It indicates the type of activity or action taken by the support agent that contributes to ticket resolution and overall customer satisfaction.  
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_category_type %} 
Groups together event categories eg. movement, assign (includes unassign and assign), group
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__movement_duplication_group %}
A unique identifier for a group of duplicated movement events.
{% enddocs %}

## Numerics

{% docs int_zendesk_support_deel_events_history__event_category_activity_rank_asc %} 
Indicates the position of this event activity in ascending order from the starting event to the ending event
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_category_activity_rank_desc %} 
Indicates the position of this event activity in descending order from the starting event to the ending event
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_starting_value_activity_rank_asc %} 
Indicates the position of this event activity value in ascending order from the starting event to the ending event
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_starting_value_activity_rank_desc %} 
Indicates the position of this event activity value in descending order from the starting event to the ending event
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_duration_in_seconds %} 
Number of seconds between "event started at" and "event ended at"
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_duration_in_business_seconds %} 
Number of seconds between "event started at" and "event ended at", excluding weekends
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__agent_response_time_in_seconds %} 
Number of seconds between "event started at" and "agent response at"
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_duration_sequence_order_asc %}
This field represents the order of events in the support ticket history when sorted by event duration in **ascending order**.  
It allows you to identify which events happened first in terms of duration, helping analyze the sequence and timing of support interactions.  
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_duration_sequence_order_desc %}
This field represents the order of events in the support ticket history when sorted by event duration in **descending order**.  
It allows you to identify which events took the longest, helping analyze critical or time-consuming support interactions.  
{% enddocs %}

## Booleans

{% docs int_zendesk_support_deel_events_history__is_event_category_first_activity %} 
Boolean to indicate whether this is the first activity in this event category on the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__is_event_category_last_activity %} 
Boolean to indicate whether this is the last activity in this event category on the ticket.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__is_agent_ooo %} 
Boolean to indicate whether the 'agent ooo' tag was added to the ticket at the time of the event
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__is_escalation_declined %} 
Only relevant for escalation events. 
Indicates if this escalation has been declined and therefore there should be a corresponding deescalation.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__is_duplicate_movement %}
A boolean indicating whether a movement event is a duplicate.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__is_movement_event_category %}
Boolean to indicate if the event category is a movement one.
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__is_cx_volume %} 
Indicates if a 'reopening' of a ticket should be counted in cx volume metrics. For L1 and L2 Support groups, this is true in the following cases:
- when the ticket is first_opened
- reopenings from 'solved' by admin/agent where the user is not JIRA (specified IDs are JIRA users)
- reopenings by end-user or when no user is recorded AND end user left a comment after the reopening
- reopenings by Jira automations/users
- when it's not been reopened by a thank you from the end user
Other cases will default to 'false'
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__is_cx_productivity %} 
Indicates if the status change should be counted as an action for the agent.
ticket moved from open/new to pending
ticket moved from open/new to on hold
ticket moved from open/new to on solved
ticket moved from on hold to on hold
{% enddocs %}

## Timestamps

{% docs int_zendesk_support_deel_events_history__event_started_at %} 
Timestamp of the event starting ie. when the field change was made
For movement events, this is when the support case moved from the ticket in "event_starting_value_raw" to the ticket in "event_ending_value_raw"
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_ended_at %} 
Timestamp of the event ending ie. when the following field change was made
For movement events, this is when the support case is moved off the ticket in "event_ending_value_raw"
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__agent_response_at %} 
Timestamp of the first response to the ticket (ie. a comment was left) by an agent after the event started
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__end_user_response_at %} 
Timestamp of the first response to the ticket (ie. a comment was left) by an end user after the event started
{% enddocs %}