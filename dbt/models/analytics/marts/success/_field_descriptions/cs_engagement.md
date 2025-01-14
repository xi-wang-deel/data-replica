# cs_engagement

{% docs cs_engagement__csm_engagement_framework_status %}
Classifies the Client's engagement level into a the CSM Engagement Framework categories to be used as an evaluation of CSM's portifolio concentration.
{% enddocs %}

{% docs cs_engagement__csm_engagement_framework_score %}
Classifies the Client's engagement level into a the CSM Engagement Framework scores to be used as an evaluation of CSM's portifolio concentration.
{% enddocs %}

{% docs cs_engagement__engagement_strength %}
Classification of the level of engagement strength for each Organization between `Disengaged`, `Low Engagement`, `High Engagement` and `Slack Engagement`.
{% enddocs %}

{% docs cs_engagement__target_baseline_csm_engagement_framework_score %}
Engagement Framework score at the baseline date, where the baseline date is the last date of the previous quarter. This baseline is used to calculate targets in Looker.
{% enddocs %}

{% docs cs_engagement__csm_engagement_framework_status_end_last_quarter %}
Defines the Organization's CSM Framework Status in the last day of the previous quarter from the reporting date. This is used as baseline for target setting.
{% enddocs %}

{% docs cs_engagement__csm_client_segment_end_last_quarter %}
The CSM Segment on the last day of the previous quarter.
{% enddocs %}

{% docs cs_engagement__was_active_end_last_quarter %}
Boolean that flags if Organization was considered Active in the last day of the previous quarter from the reporting date. Organizations flagged as True are also included in reporting for target comparison purposes.
{% enddocs %}

{% docs cs_engagement__was_onboarding_complete_end_last_quarter %}
Defines if organization had completed the onboarding process by the end of the previous quarter.
{% enddocs %}

{% docs cs_engagement__is_included_in_portfolio %}
Boolean that flags whether or not the organization should be included in portfolio reports (organization must be active in the reporting month and not belong to the 'Pooled Scale' segment).
{% enddocs %}

{% docs cs_engagement__was_included_in_portfolio_end_last_quarter %}
Boolean that flags whether or not the organization should have been included in portfolio reports at the end of the previous quarter (organization must have been active in the reporting month and not having belonged to the 'Pooled Scale' segment).
{% enddocs %}

{% docs cs_engagement__onboarding_completion_date %}
Date when the organization completed the onboarding process.
{% enddocs %}

{% docs cs_engagement__is_onboarding_complete %}
Defines if organization has completed the onboarding process by the reporting date.
{% enddocs %}