# int_account_user_events

{% docs int_account_user_events__unique_key %}
Surrogate key of based on account_user_id | event_name | event_type | event_timestamp
{% enddocs %}

{% docs int_account_user_events__event_action %}
The specific user action.
{% enddocs %}

{% docs int_account_user_events__event_category %}
The category of the action. It provides further details to action.
{% enddocs %}

{% docs int_account_user_events__event_label %}
Refers to the object the action is performed on. e.g., form title is the action is a form fill, tradeshow name is the action is an event attendance.
{% enddocs %}

{% docs int_account_user_events__event_engagement_level %}
Describes the engagement level associated with the event, providing contextual information about user interaction e.g., demo, hot lead.
This data is available exclusively for a defined subset of user actions.
{% enddocs %}

{% docs int_account_user_events__event_at %}
The timestamp of when the event occurred. This is critical for tracking the temporal sequence of events.
{% enddocs %}
