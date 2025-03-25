# int_organization_engagement_daily

{% docs int_organization_engagement_daily__account_csm_id %}
The Salesforce User ID of the assigned CSM to that Account in the reporting date.
{% enddocs %}

{% docs int_organization_engagement_daily__unique_key %}
Unique key of the model. Granular to Reporting Date & Organization ID
{% enddocs %}

{% docs int_organization_engagement_daily__csm_journey %}
CSM Journey for the organization at the reporting date.
{% enddocs %}

{% docs int_organization_engagement_daily__csm_client_segment_at_date %}
The CSM Segment at the reporting date. Assumes the first GS snapshot - Jan 23rd, 2024 - for dates before that.
{% enddocs %}

{% docs int_organization_engagement_daily__client_engagement_status %}
The engagement status of the organization in the reporting date.
{% enddocs %}

{% docs int_organization_engagement_daily__account_csm_name %}
The name of the CSM assigned to that Account in the Reporting Date.
{% enddocs %}

{% docs int_organization_engagement_daily__account_csm_email %}
The work email of the CSM assigned to that Account in the Reporting Date.
{% enddocs %}

{% docs int_organization_engagement_daily__saas_primary_product_codes_m0 %}
List of all the primary product codes that are generating revenue for the organization in the month of the reporting date.
{% enddocs %}

{% docs int_organization_engagement_daily__last_activity_date %}
Date of the last engagement qualifying activity recorded in Gainsight, before the reporting date. Engagement qualifying activity type names: 'Meeting', 'Email', 'Call', 'Client Business Review', 'Success Plan & Meeting', 'Client Visit', 'Slack/WhatsApp'.
{% enddocs %}

{% docs int_organization_engagement_daily__last_non_email_activity_date %}
Date of the last engagement qualifying activity recorded in Gainsight that is not of type 'Email', before the reporting date.
{% enddocs %}

{% docs int_organization_engagement_daily__engagement_window_length %}
Number of days which an Organization needs to have without any activity in Gainsight to be considered as disengaged. It's based on the assigned CSM segment and last month SaaS revenue.
{% enddocs %}

{% docs int_organization_engagement_daily__days_since_last_activity %}
Number of days between the the engagement qualifying activity recorded in Gainsight, before the reporting date.
{% enddocs %}

{% docs int_organization_engagement_daily__days_since_last_non_email_activity %}
Number of days between the the engagement qualifying activity recorded in Gainsight that is not of type 'Email', before the reporting date.
{% enddocs %}

{% docs int_organization_engagement_daily__is_active_in_month %}
Defines if organization is classified as Active by CS standpoint. Has already generated SaaS revenue and is not churned or churning in the month of the reporting date.
{% enddocs %}

{% docs int_organization_engagement_daily__is_almost_disengaged %}
Defines if the organization is at risk of being classified as Disengaged. Doesn't have a slack channel and is 7 days away from having a full engagement window with no activity.
{% enddocs %}

{% docs int_organization_engagement_daily__is_disengaged %}
Defines if the organization is classified as Disengaged. Is active in month, doesn't have a slack channel and hadn't any activity during the engagement widow.
{% enddocs %}

{% docs int_organization_engagement_daily__is_low_engagement %}
Defines if the organization is classified as Low Engagement. Is active in month, doesn't have a slack channel and only had activities of `Email` type in Gainsight during the engagement window.
{% enddocs %}

{% docs int_organization_engagement_daily__is_high_engagement %}
Defines if the organization is classified as Low Engagement. Is active and had activities other than `Email` in Gainsight during the engagement window OR has a slack channel.
{% enddocs %}

{% docs int_organization_engagement_daily__is_golden_organization %}
Defines if organization is golden in the reporting date.
{% enddocs %}

{% docs int_organization_engagement_daily__has_slack_channel %}
Defines if organization has a Slack channel in the reporting date.
{% enddocs %}

{% docs int_organization_engagement_daily__is_escalations_only %}
Defines if the organization's CSM journey is 'Escalations Only'.
{% enddocs %}

{% docs int_organization_engagement_daily__is_csm_scaled_pooled %}
Defines if the CSM assigned to the organization at reporting date is 'Scaled Pooled' or 'CSM team'.
{% enddocs %}

{% docs int_organization_engagement_daily__has_new_saas_primary_product_added %}
Defines if organization has started using a new SaaS revenue generating primary product when compared with 12 months before OR the first SaaS month if it has happened in less than 12 months.
{% enddocs %}

{% docs int_organization_engagement_daily__has_saas_expansion %}
Defines if organization grew its SaaS Revenue in 25% or more when compared with 12 months before OR the first SaaS month if it has happened in less than 12 months.
{% enddocs %}

{% docs int_organization_engagement_daily__has_order_form %}
Defines if organization had an active Order Form in admin in the reporting date.
{% enddocs %}

{% docs int_organization_engagement_daily__latest_order_form_end_date %}
Date on which the latest Order Form of the Organization ends.
{% enddocs %}

{% docs int_organization_engagement_daily__total_points_to_golden %}
Number of points remaining for the Organization to reach Golden status.
{% enddocs %}

{% docs int_organization_engagement_daily__saas_revenue_growth_in_window %}
SaaS Revenue growth when compared with 12 months before OR the first SaaS month if it has happened in less than 12 months.
{% enddocs %}

{% docs int_organization_engagement_daily__num_saas_primary_products_added %}
Number of SaaS revenue generating primary products increased when compared with 12 months before OR the first SaaS month if it has happened in less than 12 months.
{% enddocs %}

{% docs int_organization_engagement_daily__csm_engagement_framework_score %}
Classifies the Client's engagement level into the CSM Engagement Framework scores to be used as an evaluation of CSM's portfolio concentration.
{% enddocs %}

{% docs int_organization_engagement_daily__csm_engagement_framework_status %}
Classifies the Client's engagement level into the CSM Engagement Framework categories to be used as an evaluation of CSM's portfolio concentration.
{% enddocs %}