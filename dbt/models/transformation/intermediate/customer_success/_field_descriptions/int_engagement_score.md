# int_engagement_score

{% docs int_engagement_score__unique_key %}
The primary key for this model, created from organization id and reporting date.
{% enddocs %}

{% docs int_engagement_score__account_csm_id_end_last_quarter %}
The Salesforce User ID of the assigned CSM to that Account at the end of the previous quarter.
{% enddocs %}

{% docs int_engagement_score__client_engagement_status %}
The engagement status of the organization in the reporting date.
{% enddocs %}

{% docs int_engagement_score__saas_primary_product_codes_m0 %}
List of all the primary product codes that are generating revenue for the organization in the month of the reporting date.
{% enddocs %}

{% docs int_engagement_score__csm_engagement_framework_status %}
Classifies the Client's engagement level into the CSM Engagement Framework categories to be used as an evaluation of CSM's portfolio concentration.
{% enddocs %}

{% docs int_engagement_score__csm_engagement_framework_status_end_last_quarter %}
Defines the Organization's CSM Framework Status in the last day of the previous quarter from the reporting date. This is used as baseline for target setting.
{% enddocs %}

{% docs int_engagement_score__csm_client_segment_end_last_quarter %}
The CSM Segment on the last day of the previous quarter.
{% enddocs %}

{% docs int_engagement_score__account_csm_job_title_end_last_quarter %}
The job title (at the end of the previous quarter) of the CSM assigned to that Account in the reporting date; If the CSM joined during the quarter, this field retrieves their job title at reporting date.
{% enddocs %}

{% docs int_engagement_score__engagement_score_target_level %}
The level of the target Engagement score, based on the seniority (at the end of the previous quarter) of the CSM assigned to that Account in the reporting date (team members above Senior CSM are assigned the same level as Senior CSMs); If the CSM joined during the quarter, this field retrieves the level of the target based on the CSM's seniority at reporting date.
{% enddocs %}

{% docs int_engagement_score__first_date_reporting_quarter %}
First date of the current reporting quarter.
{% enddocs %}

{% docs int_engagement_score__date_end_last_quarter %}
Last date of the previous quarter.
{% enddocs %}

{% docs int_engagement_score__last_activity_date %}
Date of the last engagement qualifying activity recorded in Gainsight, before the reporting date. Engagement qualifying activity type names: 'Meeting', 'Email', 'Call', 'Client Business Review', 'Success Plan & Meeting', 'Client Visit', 'Slack/WhatsApp'.
{% enddocs %}

{% docs int_engagement_score__last_meeting_activity_date %}
Date of the last engagement qualifying activity recorded in Gainsight, before the reporting date. Engagement qualifying activity type 'Meeting'.
{% enddocs %}

{% docs int_engagement_score__last_non_email_activity_date %}
Date of the last engagement qualifying activity recorded in Gainsight that is not of type 'Email', before the reporting date.
{% enddocs %}

{% docs int_engagement_score__engagement_window_length %}
Number of days which an Organization needs to have without any activity in Gainsight to be considered as disengaged. It's based on the assigned CSM segment and last month SaaS revenue.
{% enddocs %}

{% docs int_engagement_score__days_since_last_activity %}
Number of days between the the engagement qualifying activity recorded in Gainsight, before the reporting date.
{% enddocs %}

{% docs int_engagement_score__days_since_last_non_email_activity %}
Number of days between the the engagement qualifying activity recorded in Gainsight that is not of type 'Email', before the reporting date.
{% enddocs %}

{% docs int_engagement_score__csm_engagement_framework_score %}
Classifies the Client's engagement level into the CSM Engagement Framework scores to be used as an evaluation of CSM's portfolio concentration.
{% enddocs %}

{% docs int_engagement_score__is_first_date_reporting_quarter %}
Boolean that flags if the reporting date corresponds to the first date of the reporting quarter.
{% enddocs %}

{% docs int_engagement_score__is_almost_disengaged %}
Defines if the organization is at risk of being classified as Disengaged. Doesn't have a slack channel and is 7 days away from having a full engagement window with no activity.
{% enddocs %}

{% docs int_engagement_score__is_disengaged %}
Defines if the organization is classified as Disengaged. Is active in month, doesn't have a slack channel and hadn't any activity during the engagement widow.
{% enddocs %}

{% docs int_engagement_score__is_low_engagement %}
Defines if the organization is classified as Low Engagement. Is active in month, doesn't have a slack channel and only had activities of `Email` type in Gainsight during the engagement window.
{% enddocs %}

{% docs int_engagement_score__is_high_engagement %}
Defines if the organization is classified as Low Engagement. Is active and had activities other than `Email` in Gainsight during the engagement window OR has a slack channel.
{% enddocs %}

{% docs int_engagement_score__is_golden_organization %}
Defines if organization is golden in the reporting date.
{% enddocs %}

{% docs int_engagement_score__was_escalations_only_end_last_quarter %}
Defines if the organization's CSM journey was 'Escalations Only' at the end of the previous quarter.
{% enddocs %}

{% docs int_engagement_score__has_new_saas_primary_product_added %}
Defines if organization has started using a new primary product when compared with 12 months before.
{% enddocs %}

{% docs int_engagement_score__has_saas_expansion %}
Defines if organization grew its SaaS Revenue in 25% or more when compared with 12 months before.
{% enddocs %}

{% docs int_engagement_score__has_order_form %}
Defines if organization had an active Order Form in admin in the reporting date.
{% enddocs %}

{% docs int_engagement_score__was_active_end_last_quarter %}
Boolean that flags if Organization was considered Active in the last day of the previous quarter from the reporting date. Organizations flagged as True are also included in reporting for target comparison purposes.
{% enddocs %}

{% docs int_engagement_score__is_included_in_portfolio %}
Boolean that flags whether or not the organization should be included in portfolio reports (organization must be active in the reporting month and not belong to the 'Pooled Scale' segment).
{% enddocs %}

{% docs int_engagement_score__was_included_in_portfolio_end_last_quarter %}
Boolean that flags whether or not the organization should have been included in portfolio reports at the end of the previous quarter (organization must have been active in the reporting month and not having belonged to the 'Pooled Scale' segment).
{% enddocs %}

{% docs int_engagement_score__is_included_in_report %}
Boolean that flags whether or not the organization should be included in any reports (is_included_in_portfolio or (was_included_in_portfolio_end_last_quarter AND was_csm_scaled_pooled_end_last_quarter)).
{% enddocs %}

{% docs int_engagement_score__was_csm_scaled_pooled_end_last_quarter %}
Defines if the CSM assigned to the organization at the end of the previous quarter was 'Scaled Pooled' or 'CSM team'.
{% enddocs %}

{% docs int_engagement_score__is_csm_first_assigned_in_quarter %}
Defines if the CSM assigned to the organization at reporting date has been first assigned to the client during the reporting quarter (i.e. the client didn't exist and/or didn't have a CSM assigned at the end of the previous quarter).
{% enddocs %}

{% docs int_engagement_score__is_csm_reassigned_in_quarter %}
Defines if the CSM assigned to the organization at reporting date is not the same CSM that was assigned at the end of the previous quarter.
{% enddocs %}

{% docs int_engagement_score__is_csm_new_joiner_in_quarter %}
Defines if the CSM assigned to the organization at reporting date has joined Deel during the reporting quarter (i.e. did not exist at the end of the previous quarter).
{% enddocs %}

{% docs int_engagement_score__total_points_to_golden %}
Number of points remaining for the Organization to reach Golden status.
{% enddocs %}

{% docs int_engagement_score__saas_revenue_growth_in_window %}
SaaS Revenue growth when compared with 12 months before.
{% enddocs %}

{% docs int_engagement_score__num_saas_primary_products_added %}
Number of distinct primary products compared with 12 months before.
{% enddocs %}

{% docs int_engagement_score__latest_order_form_end_date %}
Date on which the latest Order Form of the Organization ends.
{% enddocs %}

{% docs int_engagement_score__target_baseline_csm_engagement_framework_score %}
Engagement Framework score at the baseline date, where the baseline date is the last date of the previous quarter. This baseline is used to calculate targets in Looker.
{% enddocs %}

{% docs int_engagement_score__has_exec_engagement %}
Boolean to flag if a meeting or client visit occurred from an executive.
This is based on segment, if L1 -> Director+, L2 -> CSM Manager, L3 -> CSM.
{% enddocs %}

{% docs int_engagement_score__days_since_last_exec_activity %}
Number of days since the last executive activity was held.
{% enddocs %}

{% docs int_engagement_score__last_high_engagement_activity_date %}
Date of the last high engagement qualifying activity recorded in Gainsight, before the reporting date. High engagement qualifying activity type names: 'Meeting', 'Call', 'Client Business Review', 'Success Plan & Meeting', 'Client Visit'.
{% enddocs %}

{% docs int_engagement_score__last_low_engagement_activity_date %}
Date of the last low engagement qualifying activity recorded in Gainsight, before the reporting date. Low engagement qualifying activity type names: 'Email', 'Slack/WhatsApp'.
{% enddocs %}

{% docs int_engagement_score__days_since_last_meeting_activity %}
Number of days between the last engagement qualifying activity recorded in Gainsight that is of type 'Meeting', before the reporting date.
{% enddocs %}

{% docs int_engagement_score__days_since_last_high_engagement_activity %}
Number of days between the last high engagement qualifying activity recorded in Gainsight and the reporting date. High engagement qualifying activity type names: 'Meeting', 'Call', 'Client Business Review', 'Success Plan & Meeting', 'Client Visit'.
{% enddocs %}

{% docs int_engagement_score__days_since_last_low_engagement_activity %}
Number of days between the last high engagement qualifying activity recorded in Gainsight and the reporting date. Low engagement qualifying activity type names: 'Email', 'Slack/WhatsApp'.
{% enddocs %}

{% docs int_engagement_score__last_executive_engagement_activity_date %}
Date of the last executive activity recorded in Gainsight.
{% enddocs %}
