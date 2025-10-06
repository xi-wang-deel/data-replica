# int_mobility_feature_adoption

{% docs int_mobility_feature_adoption__case_id %}
ID of the case
{% enddocs %}

{% docs int_mobility_feature_adoption__process_id %}
ID of the process
{% enddocs %}

{% docs int_mobility_feature_adoption__adoption_status %}
Indicates whether the feature was adopted on the reporting date. A value of 1 means the feature was adopted (event_count >= 1), and 0 means it was not.
{% enddocs %}

{% docs int_mobility_feature_adoption__overall_adoption_status %}
Indicates whether the feature was adopted overall. A value of 1 means the feature was adopted (event_count >= 1), and 0 means it was not.
{% enddocs %}

{% docs int_mobility_feature_adoption__event_name %}
The name of the event, derived by concatenating the resource and action fields in lowercase with an underscore.
{% enddocs %}

{% docs int_mobility_feature_adoption__event_count %}
Represents the count of distinct activity events for a specific feature (event_name) on a given reporting date, grouped by process ID.
{% enddocs %}

{% docs int_mobility_feature_adoption__unique_key %}
A unique identifier for each record, generated as a surrogate key using the combination of event_name, reporting_date, and process_id.
{% enddocs %}

{% docs int_mobility_feature_adoption__first_adoption_date %}
Identifies the earliest reporting date when a specific feature (event_name) was first adopted (event_count > 0) for a given process ID.
{% enddocs %}

{% docs int_mobility_feature_adoption__is_active_case_on_date %}
Indicates whether the case was active on the reporting date. A value of true means the case was active (either not closed or closed after the reporting date), and false means it was not.
{% enddocs %}

{% docs int_mobility_feature_adoption__reporting_date %}
The date for which the data is reported. This is derived from the created_at field in the source data.
{% enddocs %}