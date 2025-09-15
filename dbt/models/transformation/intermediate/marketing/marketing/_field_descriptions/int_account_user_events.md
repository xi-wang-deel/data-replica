# int_account_user_events

{% docs int_account_user_events__unique_key %}
Surrogate key based on account_user_id | event_action | event_category | event_engagement_level | event_at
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

{% docs int_account_user_events__event_unique_key %}
Surrogate key to identify whole event based on event_action | event_category | event_engagement_level
{% enddocs %}

{% docs int_account_users__event_lifecycle_status %}
Indicates whether the account user was classified as `new` or `existing` at the time of the event.
A user is considered `existing` if their account generated revenue within the 6 months preceding the event; otherwise, they are classified as `new`.
{% enddocs %}

{% docs int_account_user_events__event_products_of_interest %}
List of primary products associated with the event.
{% enddocs %}

{% docs int_account_user_events__event_override_key %}
Surrogate key of ['event_action', 'event_category', 'event_override_attribute'], for score overrides
{% enddocs %}
