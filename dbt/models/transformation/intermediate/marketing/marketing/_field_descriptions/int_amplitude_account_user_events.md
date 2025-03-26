# int_amplitude_account_user_events

{% docs int_amplitude_account_user_events__unique_key %}
Surrogate key based on session_join_key | event_action | event_category | event_label | event_at
{% enddocs %}

{% docs int_amplitude_account_user_events__session_join_key %}
Mapping of Amplitude sessions based on session ID and device ID
{% enddocs %}

{% docs int_amplitude_account_user_events__event_action %}
The specific user action.
{% enddocs %}

{% docs int_amplitude_account_user_events__event_category %}
The category of the action. It provides further details to action.
{% enddocs %}

{% docs int_amplitude_account_user_events__event_label %}
Refers to the object the action is performed on. e.g., page path if the action is a page view
{% enddocs %}

{% docs int_amplitude_account_user_events__event_at %}
The timestamp of when the event occurred. This is critical for tracking the temporal sequence of events.
{% enddocs %}
