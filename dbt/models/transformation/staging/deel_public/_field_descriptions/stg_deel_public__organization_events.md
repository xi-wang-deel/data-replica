# stg_deel_public__organization_events

{% docs stg_deel_public__organization_events__event_id %}
primary key id of the event
{% enddocs %}

{% docs stg_deel_public__organization_events__organization_id %}
the id of the organization - key for joins to other tables
{% enddocs %}

{% docs stg_deel_public__organization_events__onboarding_step %}
the name of the completed onboarding step. This column refers only to events from type ONBOARDING_STEP_COMPLETED
{% enddocs %}

{% docs stg_deel_public__organization_events__onboarding_step_completed_by_profile_id %}
the profile_id which completed the step. This column refers only to events from type ONBOARDING_STEP_COMPLETED
{% enddocs %}

{% docs stg_deel_public__organization_events__event_type %}
the type of the event. This column defines the different events recorded in this table.
{% enddocs %}

{% docs stg_deel_public__organization_events__profile_id %}
the profile_id associated with the event. For some events we have more profile_id's in the PAYLOAD
{% enddocs %}

{% docs stg_deel_public__organization_events__payload %}
all the additonal data coming with the event. Its a semi-structured JSON format.
{% enddocs %}

{% docs stg_deel_public__organization_events__created_at %}
the timestamp on which the event was created.
{% enddocs %}