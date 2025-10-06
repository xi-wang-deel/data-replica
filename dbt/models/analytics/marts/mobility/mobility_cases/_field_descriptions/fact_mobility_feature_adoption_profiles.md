# fact_mobility_feature_adoption_profiles

{% docs fact_mobility_feature_adoption_profiles__activity_event_id %}
Unique identifier of the activity event.
{% enddocs %}

{% docs fact_mobility_feature_adoption_profiles__process_id %}
Generic ID through which this model can belong to multiple other models (Polymorphism)
{% enddocs %}

{% docs fact_mobility_feature_adoption_profiles__event_name %}
The name of the event, derived by concatenating the resource and action fields in lowercase with an underscore.
{% enddocs %}

{% docs fact_mobility_feature_adoption_profiles__profile_name %}
The signature name of the profile attached to the event which is derived from deel_public__profile__signature
{% enddocs %}

{% docs fact_mobility_feature_adoption_profiles__reporting_date %}
The date for which the data is reported. This is derived from the created_at field in the source data.
{% enddocs %}