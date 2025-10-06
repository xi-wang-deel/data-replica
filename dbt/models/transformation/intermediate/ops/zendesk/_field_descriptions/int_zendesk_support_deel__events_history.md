# int_zendesk_support_deel__events_history

## Strings
{% docs int_zendesk_support_deel_events_history__build_source %} 
incremental or full
{% enddocs %}

## Numerics

{% docs int_zendesk_support_deel_events_history__event_starting_value_activity_rank_asc %} 
Indicates the position of this event activity value in ascending order from the starting event to the ending event
{% enddocs %}

{% docs int_zendesk_support_deel_events_history__event_starting_value_activity_rank_desc %} 
Indicates the position of this event activity value in descending order from the starting event to the ending event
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

## Timestamps

{% docs int_zendesk_support_deel_events_history__row_last_updated_at %} 
Timestamp to indicate when this row was last updated
{% enddocs %}
