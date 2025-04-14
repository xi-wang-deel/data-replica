# int_braze_account_user_events

{% docs int_braze_account_user_events__unique_key %}
Surrogate key based on external_user_id | event_action | event_category | event_label | event_at
{% enddocs %}

{% docs int_braze_account_user_events__event_action %}
The specific user action.
{% enddocs %}

{% docs int_braze_account_user_events__event_category %}
The category of the action. It provides further details to action.
{% enddocs %}

{% docs int_braze_account_user_events__event_label %}
Refers to the object the action is performed on. e.g., page path if the action is a page view
{% enddocs %}

{% docs int_braze_account_user_events__event_at %}
The timestamp of when the event occurred. This is critical for tracking the temporal sequence of events.
{% enddocs %}

{% docs int_braze_account_user_events__external_user_id %}
Identifier for the user in Braze. This is used to link events to specific Deel users.
{% enddocs %}

{% docs int_braze_account_user_events__event_products_of_interest %}
Primary product code associated with the event extracted from Braze campaign name.
{% enddocs %}
