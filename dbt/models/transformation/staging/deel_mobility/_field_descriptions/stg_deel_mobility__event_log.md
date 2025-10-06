# stg_deel_mobility__event_log

{% docs deel_mobility_event_log__event_id %}
Activity event id
{% enddocs %}

{% docs deel_mobility_event_log__profile_id %}
Profile id for an activity event, a foreign key to the profile model
{% enddocs %}

{% docs deel_mobility_event_log__process_id %}
Generic ID through which this model can belong to multiple other models (Polymorphism)
{% enddocs %}

{% docs deel_mobility_event_log__type %}
The type of the activity event
{% enddocs %}

{% docs deel_mobility_event_log__created_at %}
Timestamp when activity event was created
{% enddocs %}

{% docs deel_mobility_event_log__updated_at %}
Timestamp when activity event was updated
{% enddocs %}

{% docs deel_mobility_event_log__details %}
Stores the information about an specific event (can have different information depending on the type of activity event)
{% enddocs %}