# int_organization_deelhr_daily

{% docs int_organization_deelhr_daily__organization_id %}
The id of the organization - key for joins to other tables
{% enddocs %}

{% docs int_organization_deelhr_daily__business_unit %}
The business unit to which the organization belongs.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_custom_data_reports %}
The number of custom data reports accessed by the organization on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_custom_fields %}
The number of times custom fields were utilized by the organization on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_dashboards %}
The count of dashboard accesses by the organization on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_direct_employees %}
The total number of direct employees associated with the organization.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_direct_employees_logged_in %}
Number of direct employees who logged in on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_direct_employees_offboarded %}
Counts the number of employees offboarded on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_direct_employees_onboarded %}
Number of times direct employees were onboarded on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_mass_edits %}
Tracks the number of mass edit operations performed by the organization on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_org_chart %}
Number of times the organization chart feature was accessed on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_time_offs %}
Count of time-off requests or management actions by the organization on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_workflows %}
Indicates the number of times workflow-related features were used by the organization on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__reporting_date %}
Any day from 2018 until the current date.
{% enddocs %}

{% docs int_organization_deelhr_daily__is_deel_hr_auto_enabled %}
Indicates whether the auto-enable feature for Deel HR is activated for the organization.
{% enddocs %}

{% docs int_organization_deelhr_daily__is_deel_hr_enabled %}
Has Deel Engage feature enabled?
{% enddocs %}

{% docs int_organization_deelhr_daily__unique_key %}
Serves as the primary key for the table, uniquely identifying each record.
{% enddocs %}

{% docs int_organization_deelhr_daily__aha_activation_date %}
The date when AHA (Automated HR Activities) were first activated for the organization.
{% enddocs %}

{% docs int_organization_deelhr_daily__are_direct_employees_logged_in_on_date %}
Boolean flag indicating if any direct employee logged in on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__are_direct_employees_offboarded_on_date %}
Boolean flag showing whether any direct employees were offboarded on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__are_direct_employees_onboarded_on_date %}
Boolean flag indicating if any direct employees were onboarded on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__habit_activation_date %}
The date when habit-based features were activated for the organization.
{% enddocs %}

{% docs int_organization_deelhr_daily__is_custom_data_reports_used_on_date %}
Boolean flag indicating whether custom data reports were accessed on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__is_custom_fields_used_on_date %}
Shows whether custom fields were used by the organization on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__is_dashboards_used_on_date %}
Indicates if dashboards were accessed by the organization on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__is_deel_hr_feature_active_on_date %}
Boolean flag denoting if any Deel HR feature was active for the organization on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__is_hr_aha_active_on_date %}
Boolean indicator if HR AHA (Automated HR Activities) were active on the date.
{% enddocs %}

{% docs int_organization_deelhr_daily__is_hr_habit_active_on_date %}
Boolean flag that indicates if the habit is active on the date - once a habit or setup date is established, it will be forever true.
{% enddocs %}

{% docs int_organization_deelhr_daily__is_hr_setup_active_on_date %}
Boolean flag that indicates if the setup is active
{% enddocs %}

{% docs int_organization_deelhr_daily__is_mass_edits_used_on_date %}
Reflects whether mass edits were performed by the organization on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__is_org_chart_used_on_date %}
Indicates if the org chart feature was utilized by the organization on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__is_time_offs_used_on_date %}
Shows if any time-off related features were used by the organization on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__is_workflow_used_on_date %}
Boolean flag indicating if workflow features were used by the organization on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__setup_activation_date %}
The date when setup for Deel HR features was completed for the organization.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_number_of_workers_mass_edited %}
The date when setup for Deel HR features was completed for the organization.
{% enddocs %}

{% docs int_organization_deelhr_daily__daily_sum_features_used %}
Total count of features used by an organization
{% enddocs %}

{% docs int_organization_deelhr_daily__primary_product_code %}
The primary product code of the product. Mapping done via seed (search_keywords_business_units_product_code_mapping)
{% enddocs %}

{% docs has_sub_feature_adoption %}
Organizations who meet the following criteria:
    1. Substitute Approver configured
    2. Level of Approval Hierarchy configured
    3. Total Levels /policy distribution chart
    4. Type distribution chart (Worker Relation etc.)
    5. Have notifications enabled
    6. Have reminders turned on
{% enddocs %}

{% docs int_organization_deelhr_daily__has_sub_feature_adoption_on_date %}
Indicates whether the organization has adopted sub-features on the specified date
{% enddocs %}

{% docs int_organization_deelhr_daily__has_active_approval_policy_on_date %}
Indicates whether the organization has an active approval policy on the specified date
{% enddocs %}

{% docs int_organization_deelhr_daily__has_substitute_approver_configured_on_date %}
Indicates whether the organization has a substitute approver configured on the specified date
{% enddocs %}

{% docs int_organization_deelhr_daily__has_policy_engagement_on_date %}
Indicates whether the organization has policy engagement on the specified date
{% enddocs %}

{% docs int_organization_deelhr_daily__has_setup_moment_on_date %}
Date on which the organization likely added most of their workforce (i.e. active workers >= total workforce)
{% enddocs %}

{% docs int_organization_deelhr_daily__has_aha_moment_on_date %}
Date on which the organization first experiences the value proposition of the product (i.e. approves first time off request), the setup moment must be completed for this to activate
{% enddocs %}

{% docs int_organization_deelhr_daily__has_habit_moment_on_date %}
Date on which the organization has likely developed a habit of using the product (i.e. An organization performs 5 deel hr actions in a window of 5 days), the aha moment must be completed for this to activate
{% enddocs %}

{% docs int_organization_deelhr_daily__is_organization_active_on_date %}
Indicates if an organization is active on a given date based on having positive daily SaaS/service revenue or active contracts
{% enddocs %}

{% docs int_organization_deelhr_daily__has_retained_custom_report_last_30d %}
Indicates if any report load action has been has been triggered at least 1 time in the last 30 days
{% enddocs %}

{% docs int_organization_deelhr_daily__count_teams_created %}
This metric counts the number of teams created within all departments for a given organization
{% enddocs %}

{% docs int_organization_deelhr_daily__count_relationships_assigned %}
This metric counts the number of distinct parent-child relationships assigned within the organization. A parent typically represents a managerial or supervisory role, while the child represents a subordinate
{% enddocs %}

{% docs int_organization_deelhr_daily__has_majority_worker_relationships %}
This is a rolling sum that tracks whether the number of distinct parent-child relationships assigned over time meets or exceeds 50% of the active worker count within an organization
{% enddocs %}

{% docs int_organization_deelhr_daily__has_org_structure_or_worker_relations_adopted %}
This column tracks whether an organization has adopted either Org Structures or Worker Relations, or both
{% enddocs %}


{% docs int_organization_deelhr_daily__count_active_workers_eor %}
Count of active eor workers
{% enddocs %}

{% docs int_organization_deelhr_daily__count_active_workers_gp %}
Count of active gp workers
{% enddocs %}

{% docs int_organization_deelhr_daily__count_recipients_last_6_months_eor %}
Count of eor recipients in last 6 months
{% enddocs %}

{% docs int_organization_deelhr_daily__count_recipients_last_6_months_gp %}
Count of gp recipients in last 6 months
{% enddocs %}

{% docs int_organization_deelhr_daily__has_time_off_sync_last_90d %}
A flag if the org had a time off integration sync in last 90d
{% enddocs %}

{% docs count_demographic_fields_enabled_to_date %}
The count of demographic fields enabled till the date
{% enddocs %}

{% docs count_demographic_fields_disabled_to_date %}
The count of demographic fields disabled till the date
{% enddocs %}

{% docs count_demographic_fields_filled_on_date %}
The count of demographic fields filled on the date
{% enddocs %}

{% docs count_demographic_fields_filled_to_date %}
The count of demographic fields filled till the date
{% enddocs %}

{% docs count_time_off_policies_created_to_date %}
cumulative count of policies created
{% enddocs %}

{% docs count_time_off_policies_assigned_to_date %}
cumulative count of policies assigned
{% enddocs %}

{% docs count_workers_eligible_for_demographic_fields %}
Count of workers that were eligible to fill the fields on said date for that org. Workers counted once per demographic field
{% enddocs %}

{% docs count_gender_fields_filled_to_date %}
The count of demographic gender field filled till the date{% enddocs %}

{% docs count_workers_eligible_for_gender_field %}
Count of workers that were eligible to fill the gender field on said date for that org. Workers counted once per demographic field
{% enddocs %}

{% docs count_ethnicity_fields_filled_to_date %}
The count of demographic ethnicity field filled till the date{% enddocs %}

{% docs count_workers_eligible_for_ethnicity_field %}
Count of workers that were eligible to fill the ethnicity field on said date for that org. Workers counted once per demographic field
{% enddocs %}

{% docs count_lightweight_profiles %}
The count of active users with lightweight app experience
{% enddocs %}

{% docs count_lightweight_profiles_offboarded %}
The count of users with lightweight app experience offboarded
{% enddocs %}

{% docs are_lightweight_profiles_offboarded_on_date %}
If any users with lightweight app experience were offboarded on date
{% enddocs %}

{% docs count_lightweight_profiles_onboarded %}
The count of users with lightweight app experience onboarded
{% enddocs %}

{% docs are_lightweight_profiles_onboarded_on_date %}
If any users with lightweight app experience were onboarded on date
{% enddocs %}
