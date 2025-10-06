# int_mobility_activity_events

{% docs int_mobility_activity_events__activity_event_id %}
Unique identifier of the activity event.
{% enddocs %}

{% docs int_mobility_activity_events__external_profile_id %}
Unique identifier of the external profile. The public id of the main backend profile of the person that triggered that event. If it is null, we assume that the event was triggered by the system.
{% enddocs %}

{% docs int_mobility_activity_events__process_id %}
Generic ID through which this model can belong to multiple other models (Polymorphism)
{% enddocs %}

{% docs int_mobility_activity_events__profile_id %}
Profile id for an activity event, a foreign key to the profile model
{% enddocs %}

{% docs int_mobility_activity_events__action %}
The action performed in the activity event. This describes what happened during the event.
{% enddocs %}

{% docs int_mobility_activity_events__agent_full_name %}
Name of the agent who shipped the case
{% enddocs %}

{% docs int_mobility_activity_events__agent_type %}
Type of agent
{% enddocs %}

{% docs int_mobility_activity_events__details %}
Stores the information about an specific event (can have different information depending on the type of activity event)
{% enddocs %}

{% docs int_mobility_activity___friendly_name %}
The user-friendly display of the event
{% enddocs %}

{% docs int_mobility_activity___kind %}
The type of activity event, with values such as In progress, Action, Neutral/Negative/Positive Final
{% enddocs %}

{% docs int_mobility_activity_events__message %}
Message in the case note
{% enddocs %}

{% docs int_mobility_activity_events__note_type %}
Type of the note
{% enddocs %}

{% docs int_mobility_activity_events__prev_agent_full_name %}
Name of the agent who shipped the case
{% enddocs %}

{% docs int_mobility_activity_events__resource %}
The resource associated with the activity event. This could represent the entity or object that the event is related to.
{% enddocs %}

{% docs int_mobility_activity_events__status %}
Status that the process was changed too
{% enddocs %}

{% docs int_mobility_activity_events__type %}
The type of the activity event
{% enddocs %}

{% docs int_mobility_activity_events__created_at %}
Timestamp when activity event was created
{% enddocs %}

{% docs int_mobility_activity_events__updated_at %}
Timestamp when activity event was updated
{% enddocs %}