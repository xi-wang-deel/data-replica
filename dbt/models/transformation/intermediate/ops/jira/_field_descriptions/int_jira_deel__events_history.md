

# int_jira_deel__events_history

{% docs int_jira_deel_events_history__event_category %}
Category to identify the event tracked
{% enddocs %}

{% docs int_jira_deel_events_history__event_type %}
Type of event within each category.
{% enddocs %}

{% docs int_jira_deel_events_history__author_name %}
The name of the user who triggered the event.
{% enddocs %}

{% docs int_jira_deel_events_history__event_starting_name %}
The name or type of event we are tracking. An events can be a simple field change like for e.g: (status change, assignment change) or can track custom events like for e.g: (Hanlding).
{% enddocs %}

{% docs int_jira_deel_events_history__event_starting_value_name %}
The value associated with the event. Useful specially for custom events to identify the nature of the starting event.
{% enddocs %}

{% docs int_jira_deel_events_history__event_ending_name %}
The event type associated with the subsequent event.
{% enddocs %}

{% docs int_jira_deel_events_history__event_ending_value_raw %}
The value associated with the subsequent event.
{% enddocs %}

{% docs int_jira_deel_events_history__event_ending_value_name %}
The Event Name associated with the subsequent event.
{% enddocs %} 

{% docs int_jira_deel_events_history__event_status %}
The status of the JIRA issue for the event.
{% enddocs %} 

{% docs int_jira_deel_events_history__event_assignee %}
The assignee of the JIRA issue for the event.
{% enddocs %} 

{% docs int_jira_deel_events_history__event_category_activity_sequence_order_asc %}
Specifies the chronological order within an Event Category, based on the time the subevent took place in the Category.
{% enddocs %} 

{% docs int_jira_deel_events_history__event_category_activity_sequence_order_desc %}
Specifies the chronological order within an Event Category, based on the time the subevent took place in the Category.
{% enddocs %} 

{% docs int_jira_deel_events_history__is_event_category_first_activity %}
Returns True if the event marks the initial occurrence within its category for the associated JIRA ticket.
{% enddocs %} 

{% docs int_jira_deel_events_history__is_event_category_last_activity %}
Returns True if the event marks the last occurrence within its category for the associated JIRA ticket.
{% enddocs %}

{% docs int_jira_deel_events_history__event_started_at %}
The timestamp when the event started.
{% enddocs %}

{% docs int_jira_deel_events_history__event_ended_at %}
The timestamp when the event ended.
{% enddocs %}

{% docs int_jira_deel_events_history__response_time_at %}
The timestamp when the response was submitted within each event.
{% enddocs %} 

{% docs int_jira_deel_events_history__event_duration_in_seconds %}
The duration of the event in seconds. Time between event_started_at & event_ended_at.
{% enddocs %} 

{% docs int_jira_deel_events_history__response_time_in_seconds %}
The response time (duration between event initiation and response initiation) in seconds.
{% enddocs %} 
