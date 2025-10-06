# int_organization_deelhr_daily

{% docs int_organization_deelhr_daily__organization_id %}
The id of the organization - key for joins to other tables
{% enddocs %}

{% docs int_organization_deelhr_daily__business_unit %}
The business unit to which the organization belongs.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_direct_employees %}
The total number of direct employees associated with the organization.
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

{% docs int_organization_deelhr_daily__habit_activation_date %}
The date when habit-based features were activated for the organization.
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

{% docs int_organization_deelhr_daily__setup_activation_date %}
The date when setup for Deel HR features was completed for the organization.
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

{% docs int_organization_deelhr_daily__is_organization_active_on_date %}
Indicates if an organization is active on a given date based on having positive daily SaaS/service revenue or active contracts
{% enddocs %}

{% docs int_organization_deelhr_daily__has_retained_custom_report_last_30d %}
Indicates if any report load action has been has been triggered at least 1 time in the last 30 days
{% enddocs %}

{% docs int_organization_deelhr_daily__eor_active_workers %}
Count of active eor workers
{% enddocs %}

{% docs int_organization_deelhr_daily__gp_active_workers %}
Count of active gp workers
{% enddocs %}

{% docs int_organization_deelhr_daily__ic_active_workers %}
Count of active ic workers
{% enddocs %}

{% docs int_organization_deelhr_daily__peo_active_workers %}
Count of active peo workers
{% enddocs %}
{% docs int_organization_deelhr_daily__hris_active_workers %}
Count of active hris workers
{% enddocs %}

{% docs int_organization_deelhr_daily__count_recipients_last_6_months_eor %}
Count of eor recipients in last 6 months
{% enddocs %}

{% docs int_organization_deelhr_daily__count_recipients_last_6_months_gp %}
Count of gp recipients in last 6 months
{% enddocs %}

{% docs int_organization_deelhr_daily__count_recipients_last_6_months_ic %}
Count of ic recipients in last 6 months
{% enddocs %}

{% docs int_organization_deelhr_daily__count_recipients_last_6_months_peo %}
Count of peo recipients in last 6 months
{% enddocs %}
{% docs int_organization_deelhr_daily__count_recipients_last_6_months_hris %}
Count of hris recipients in last 6 months
{% enddocs %}

{% docs int_organization_deelhr_daily__has_time_off_sync_last_90d %}
A flag if the org had a time off integration sync in last 90d
{% enddocs %}

{% docs int_organization_deelhr_daily__count_time_off_policies_created_to_date %}
cumulative count of policies created
{% enddocs %}

{% docs int_organization_deelhr_daily__count_time_off_policies_assigned_to_date %}
cumulative count of policies assigned
{% enddocs %}
{% docs int_organization_deelhr_daily__count_lightweight_profiles %}
The count of active users with lightweight app experience
{% enddocs %}

{% docs int_organization_deelhr_daily__count_lightweight_profiles_offboarded %}
The count of users with lightweight app experience offboarded
{% enddocs %}

{% docs int_organization_deelhr_daily__are_lightweight_profiles_offboarded_on_date %}
If any users with lightweight app experience were offboarded on date
{% enddocs %}

{% docs int_organization_deelhr_daily__count_lightweight_profiles_onboarded %}
The count of users with lightweight app experience onboarded
{% enddocs %}

{% docs int_organization_deelhr_daily__are_lightweight_profiles_onboarded_on_date %}
If any users with lightweight app experience were onboarded on date
{% enddocs %}

{% docs int_organization_deelhr_daily__count_number_of_workers_mass_edited %}
The date when setup for Deel HR features was completed for the organization.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_relationships_assigned %}
This metric counts the number of distinct parent-child relationships assigned within the organization. A parent typically represents a managerial or supervisory role, while the child represents a subordinate
{% enddocs %}

{% docs int_organization_deelhr_daily__has_majority_worker_relationships %}
This metric tracks whether the number of workers assigned to an org structure over time meets or exceeds 50% of the active worker count within an organization
{% enddocs %}

{% docs int_organization_deelhr_daily__count_teams_created %}
This metric counts the number of teams created within all departments for a given organization
{% enddocs %}

{% docs int_organization_deelhr_daily__count_workers_with_assigned_relationships_to_date %}
This metric counts the number of active workers with any worker relationship assigned to date for a given organization
{% enddocs %}

{% docs int_organization_deelhr_daily__count_workers_with_assigned_manager_to_date %}
This metric counts the number of active workers with a manager assigned to date for a given organization
{% enddocs %}

{% docs int_organization_deelhr_daily__count_workers_with_assigned_other_relationships_to_date %}
This metric counts the number of active workers with a relationship other than manager assigned to date for a given organization
{% enddocs %}

{% docs int_organization_deelhr_daily__count_workers_with_assigned_structures_to_date %}
This metric counts the number of active workers with an org structure assigned to date for a given organization
{% enddocs %}

{% docs int_organization_deelhr_daily__has_majority_org_structure_assigned %}
This metric tracks whether the number of workers assigned to an org structure over time meets or exceeds 50% of the active worker count within an organization
{% enddocs %}

{% docs int_organization_deelhr_daily__has_reached_org_structure_setup %}
This metric tracks whether the organization has at least 1 org structure with a value, a worker assigned to an org structure and a worker assigned to a relationship
{% enddocs %}

{% docs int_organization_deelhr_daily__count_active_workers %}
Count of hris profiles with at least 1 active contract.
{% enddocs %}

{% docs int_organization_deelhr_daily__is_org_chart_enabled %}
Whether the Org Chart is enabled for the organization
{% enddocs %}

{% docs int_organization_deelhr_daily__is_org_chart_disabled_for_any_worker_type %}
Whether the Org Chart visualization is disabled for any of the organization's worker types
{% enddocs %}

{% docs int_organization_deelhr_daily__has_workforce_planning_enabled_on_date %}
True if workforce planning was enabled on the reporting date for that organization.
{% enddocs %}

{% docs int_organization_deelhr_daily__has_created_first_job_request %}
True if the organization has created at least one job request.
{% enddocs %}

{% docs int_organization_deelhr_daily__has_created_first_job_position %}
True if the organization has created at least one job position.
{% enddocs %}

{% docs int_organization_deelhr_daily__has_created_first_job_profile %}
True if the organization has created at least one job profile.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_custom_fields_used %}
The number of times custom fields were utilized by the organization on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_custom_data_reports %}
The number of custom data reports accessed by the organization on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__count_dashboards %}
The count of dashboard accesses by the organization on the specified date.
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

{% docs int_organization_deelhr_daily__are_direct_employees_logged_in_on_date %}
Boolean flag indicating if any direct employee logged in on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__are_direct_employees_offboarded_on_date %}
Boolean flag showing whether any direct employees were offboarded on the specified date.
{% enddocs %}

{% docs int_organization_deelhr_daily__are_direct_employees_onboarded_on_date %}
Boolean flag indicating if any direct employees were onboarded on the specified date.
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

{% docs int_organization_deelhr_daily__time_tracking_shift_entries %}
The total number of distinct shift entries created via the time tracking API for the organization on the reporting date.
{% enddocs %}

{% docs int_organization_deelhr_daily__time_tracking_api_base_url %}
The base URL of the time tracking API endpoint used for the organization's requests.
{% enddocs %}

{% docs int_organization_deelhr_daily__time_tracking_api_requests %}
The total number of API requests made by the organization to the time tracking endpoint on the reporting date.
{% enddocs %}

{% docs int_organization_deelhr_daily__time_tracking_failed_api_requests %}
The total number of failed API requests made by the organization to the time tracking endpoint on the reporting date.
{% enddocs %}

{% docs int_organization_deelhr_daily__number_days_since_engagement_decrease %}
The number of days that have passed since the organization's engagement status with the Deel HR platform has decreased. Only valid for organizations that have reached Habit moment and whose engagement have since then decreased.
{% enddocs %}

{% docs int_organization_deelhr_daily__habit_organization_engagement_status %}
The engagement status with the Deel HR platform. Only valid for organizations that have reached Habit moment.
{% enddocs %}

{% docs int_organization_deelhr_daily__perc_workers_assigned_manager %}
Percentage of active worker that have a manager assigned
{% enddocs %}

{% docs int_organization_deelhr_daily__perc_workers_assigned_other_relationships %}
Percentage of active worker that have a non-manager relation assigned
{% enddocs %}

{% docs int_organization_deelhr_daily__perc_workers_assigned_org_structure %}
Percentage of active worker that have an org structure assigned
{% enddocs %}

{% docs int_organization_deelhr_daily__perc_workers_assigned_relationships %}
Percentage of active worker that have a worker relation assigned
{% enddocs %}

{% docs int_organization_deelhr_daily__has_created_first_workflow %}
Whether the organization has created its first workflow.
{% enddocs %}

{% docs int_organization_deelhr_daily__has_executed_first_global_workflow %}
Whether any global workflow has ever been executed for the organization.
{% enddocs %}
