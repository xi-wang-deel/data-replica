# cs_engagement

{% docs cs_engagement__account_csm_id_end_last_quarter %}
The Salesforce User ID of the assigned CSM to that Account at the end of the previous quarter.
{% enddocs %}

{% docs cs_engagement__csm_engagement_framework_status %}
Classifies the Client's engagement level into the CSM Engagement Framework categories to be used as an evaluation of CSM's portfolio concentration.
{% enddocs %}

{% docs cs_engagement__csm_engagement_framework_score %}
Classifies the Client's engagement level into the CSM Engagement Framework scores to be used as an evaluation of CSM's portfolio concentration.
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

{% docs cs_engagement__account_csm_job_title_end_last_quarter %}
The job title (at the end of the previous quarter) of the CSM assigned to that Account in the reporting date; If the CSM joined during the quarter, this field retrieves their job title at reporting date.
{% enddocs %}

{% docs cs_engagement__account_csm_job_title_adjusted_end_last_quarter %}
The simplified job title (at the end of the previous quarter) of the CSM assigned to that Account in the reporting date; If the CSM joined during the quarter, this field retrieves their simplified job title at reporting date.
{% enddocs %}

{% docs cs_engagement__engagement_score_target_level %}
The level of the target Engagement score, based on the seniority (at the end of the previous quarter) of the CSM assigned to that Account in the reporting date (team members above Senior CSM are assigned the same level as Senior CSMs); If the CSM joined during the quarter, this field retrieves the level of the target based on the CSM's seniority at reporting date.
{% enddocs %}

{% docs cs_engagement__is_last_available_reporting_date %}
Boolean that defines if the Reporting Date corresponds to the last available (to be used as a filter in Looker in order to see the latest data).
{% enddocs %}

{% docs cs_engagement__is_first_date_reporting_quarter %}
Boolean that flags if the reporting date corresponds to the first date of the reporting quarter.
{% enddocs %}

{% docs cs_engagement__was_active_end_last_quarter %}
Boolean that flags if Organization was considered Active in the last day of the previous quarter from the reporting date. Organizations flagged as True are also included in reporting for target comparison purposes.
{% enddocs %}

{% docs cs_engagement__was_onboarding_complete_end_last_quarter %}
Defines if organization had completed the onboarding process by the end of the previous quarter.
{% enddocs %}

{% docs cs_engagement__was_escalations_only_end_last_quarter %}
Defines if the organization's CSM journey was 'Escalations Only' at the end of the previous quarter.
{% enddocs %}

{% docs cs_engagement__was_csm_scaled_pooled_end_last_quarter %}
Defines if the CSM assigned to the organization at the end of the previous quarter was 'Scaled Pooled' or 'CSM team'.
{% enddocs %}

{% docs cs_engagement__is_csm_first_assigned_in_quarter %}
Defines if the CSM assigned to the organization at reporting date has been first assigned to the client during the reporting quarter (i.e. the client didn't exist and/or didn't have a CSM assigned at the end of the previous quarter).
{% enddocs %}

{% docs cs_engagement__is_csm_reassigned_in_quarter %}
Defines if the CSM assigned to the organization at reporting date is not the same CSM that was assigned at the end of the previous quarter.
{% enddocs %}

{% docs cs_engagement__is_csm_new_joiner_in_quarter %}
Defines if the CSM assigned to the organization at reporting date has joined Deel during the reporting quarter (i.e. did not exist at the end of the previous quarter).
{% enddocs %}

{% docs cs_engagement__is_included_in_portfolio %}
Boolean that flags whether or not the organization should be included in portfolio reports (organization must be active in the reporting month and not belong to the 'Pooled Scale' segment).
{% enddocs %}

{% docs cs_engagement__was_included_in_portfolio_end_last_quarter %}
Boolean that flags whether or not the organization should have been included in portfolio reports at the end of the previous quarter (organization must have been active in the reporting month and not having belonged to the 'Pooled Scale' segment).
{% enddocs %}

{% docs cs_engagement__is_included_in_report %}
Boolean that flags whether or not the organization should be included in any reports (is_included_in_portfolio or (was_included_in_portfolio_end_last_quarter AND was_csm_scaled_pooled_end_last_quarter)).
{% enddocs %}

{% docs cs_engagement__onboarding_completion_date %}
Date when the organization completed the onboarding process.
{% enddocs %}

{% docs cs_engagement__is_onboarding_complete %}
Defines if organization has completed the onboarding process by the reporting date.
{% enddocs %}

{% docs cs_engagement__first_date_reporting_quarter %}
First date of the current reporting quarter.
{% enddocs %}

{% docs cs_engagement__date_end_last_quarter %}
Last date of the previous quarter.
{% enddocs %}