# int_deel_hr_adopters_disengagement_intervals

{% docs int_deel_hr_adopters_disengagement_intervals__unique_key %}
Unique key of the table, composed by the organization and the date of the disengagement date.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__organization_id %}
Unique identifier for the organization.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__last_habit_date %}
The most recent date on which the organization met the conditions for the 'Habit' moment.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__engagement_decrease_date %}
The date on which a significant decrease in engagement was first detected for the organization.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__engagement_decrease_reason %}
The primary reason attributed to the decrease in engagement, such as reduced feature usage.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__reengaged_date %}
The date on which a previously disengaged or at-risk organization became fully engaged again.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__reengagement_reason %}
The likely reason or event that triggered the organization's re-engagement with the platform.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__at_risk_date %}
The date the organization was first flagged as being 'at risk' of disengaging based on reduced activity.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__disengaged_date %}
The date the organization was confirmed as being fully 'disengaged' or churned.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__features_used_on_last_engaged_date %}
An array or list of features the organization was actively using on their last date of full engagement.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__disengaged_features_on_current_date %}
A list of key features that the organization has stopped using as of the reporting date.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__features_used_on_current_date %}
A list of key features that the organization is still actively using as of the reporting date.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__number_disengaged_features_on_current_date %}
The total count of key features that the organization has stopped using as of the reporting date.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__disengaged_features_on_at_risk_date %}
A list of features the organization had already stopped using when they were first flagged as 'at risk'.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__features_used_on_at_risk_date %}
A list of features the organization was still using on the date they were flagged as 'at risk'.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__number_disengaged_features_on_at_risk_date %}
The total count of key features the organization had stopped using when they were flagged as 'at risk'.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__days_from_previous_warning %}
The number of days that have passed since the organization's previous 'at risk' or 'disengaged' warning.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__reengaged_features_on_reengaged_date %}
A list of features the organization restarted using at the moment they re-engaged with deel.
{% enddocs %}

{% docs int_deel_hr_adopters_disengagement_intervals__number_reengaged_features_on_reengaged_date %}
The total count of keyfeatures the organization restarted using at the moment they re-engaged with deel.
{% enddocs %}
