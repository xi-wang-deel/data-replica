-- golden_deel_history.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['daily', 'product'],
) }}

with versions as (
    select
        *,
        coalesce(lead(version_date, 1) over (order by version_date), current_timestamp) as version_end_date
    from {{ ref('inc_versions_golden_deel_history') }}
),

-- Only keep records computed between valid version dates
final as (
    select distinct hist.*
    from {{ ref('int_golden_deel_history') }} as hist
        cross join versions as ver
    where
        ver.is_valid
        and hist.observed_at between ver.version_date and ver.version_end_date
        and hist.observed_at >= '2023-11-20'
    -- Only keep the most recent record per day
    qualify row_number() over (partition by hist.organization_id, hist.observed_at::date order by hist.observed_at desc) = 1
)

select
    final.*,

    -- Golden Deel flag
    coalesce(final.is_golden_organization, false) = true
    and coalesce(history_day.is_golden_organization, false) = true as is_org_ongoing_adopter_of_golden_status_day,
    coalesce(final.is_golden_organization, false) = true
    and coalesce(history_day.is_golden_organization, false) = false as is_org_new_adopter_of_golden_status_day,
    coalesce(final.is_golden_organization, false) = false
    and coalesce(history_day.is_golden_organization, false) = true as is_org_churned_adopter_of_golden_status_day,

    coalesce(final.is_golden_organization, false) = true
    and coalesce(history_week.is_golden_organization, false) = true as is_org_ongoing_adopter_of_golden_status_week,
    coalesce(final.is_golden_organization, false) = true
    and coalesce(history_week.is_golden_organization, false) = false as is_org_new_adopter_of_golden_status_week,
    coalesce(final.is_golden_organization, false) = false
    and coalesce(history_week.is_golden_organization, false) = true as is_org_churned_adopter_of_golden_status_week,

    coalesce(final.is_golden_organization, false) = true
    and coalesce(history_month.is_golden_organization, false) = true as is_org_ongoing_adopter_of_golden_status_month,
    coalesce(final.is_golden_organization, false) = true
    and coalesce(history_month.is_golden_organization, false) = false as is_org_new_adopter_of_golden_status_month,
    coalesce(final.is_golden_organization, false) = false
    and coalesce(history_month.is_golden_organization, false) = true as is_org_churned_adopter_of_golden_status_month,


    --_feature_workflows
    coalesce(final.points_feature_workflows, 0) = 1
    and coalesce(history_day.points_feature_workflows, 0) = 1 as is_org_ongoing_adopter_of_feature_workflows_day,
    coalesce(final.points_feature_workflows, 0) = 1
    and coalesce(history_day.points_feature_workflows, 0) = 0 as is_org_new_adopter_of_feature_workflows_day,
    coalesce(final.points_feature_workflows, 0) = 0
    and coalesce(history_day.points_feature_workflows, 0) = 1 as is_org_churned_adopter_of_feature_workflows_day,
    coalesce(final.points_feature_workflows, 0) = 1
    and coalesce(history_week.points_feature_workflows, 0) = 1 as is_org_ongoing_adopter_of_feature_workflows_week,
    coalesce(final.points_feature_workflows, 0) = 1
    and coalesce(history_week.points_feature_workflows, 0) = 0 as is_org_new_adopter_of_feature_workflows_week,
    coalesce(final.points_feature_workflows, 0) = 0
    and coalesce(history_week.points_feature_workflows, 0) = 1 as is_org_churned_adopter_of_feature_workflows_week,
    coalesce(final.points_feature_workflows, 0) = 1
    and coalesce(history_month.points_feature_workflows, 0) = 1 as is_org_ongoing_adopter_of_feature_workflows_month,
    coalesce(final.points_feature_workflows, 0) = 1
    and coalesce(history_month.points_feature_workflows, 0) = 0 as is_org_new_adopter_of_feature_workflows_month,
    coalesce(final.points_feature_workflows, 0) = 0
    and coalesce(history_month.points_feature_workflows, 0) = 1 as is_org_churned_adopter_of_feature_workflows_month,
    --_feature_org_chart
    coalesce(final.points_feature_org_chart, 0) = 1
    and coalesce(history_day.points_feature_org_chart, 0) = 1 as is_org_ongoing_adopter_of_feature_org_chart_day,
    coalesce(final.points_feature_org_chart, 0) = 1
    and coalesce(history_day.points_feature_org_chart, 0) = 0 as is_org_new_adopter_of_feature_org_chart_day,
    coalesce(final.points_feature_org_chart, 0) = 0
    and coalesce(history_day.points_feature_org_chart, 0) = 1 as is_org_churned_adopter_of_feature_org_chart_day,
    coalesce(final.points_feature_org_chart, 0) = 1
    and coalesce(history_week.points_feature_org_chart, 0) = 1 as is_org_ongoing_adopter_of_feature_org_chart_week,
    coalesce(final.points_feature_org_chart, 0) = 1
    and coalesce(history_week.points_feature_org_chart, 0) = 0 as is_org_new_adopter_of_feature_org_chart_week,
    coalesce(final.points_feature_org_chart, 0) = 0
    and coalesce(history_week.points_feature_org_chart, 0) = 1 as is_org_churned_adopter_of_feature_org_chart_week,
    coalesce(final.points_feature_org_chart, 0) = 1
    and coalesce(history_month.points_feature_org_chart, 0) = 1 as is_org_ongoing_adopter_of_feature_org_chart_month,
    coalesce(final.points_feature_org_chart, 0) = 1
    and coalesce(history_month.points_feature_org_chart, 0) = 0 as is_org_new_adopter_of_feature_org_chart_month,
    coalesce(final.points_feature_org_chart, 0) = 0
    and coalesce(history_month.points_feature_org_chart, 0) = 1 as is_org_churned_adopter_of_feature_org_chart_month,
    --_feature_deel_hr
    coalesce(final.points_feature_deel_hr, 0) >= 1
    and coalesce(history_day.points_feature_deel_hr, 0) >= 1 as is_org_ongoing_adopter_of_feature_deel_hr_day,
    coalesce(final.points_feature_deel_hr, 0) >= 1
    and coalesce(history_day.points_feature_deel_hr, 0) = 0 as is_org_new_adopter_of_feature_deel_hr_day,
    coalesce(final.points_feature_deel_hr, 0) = 0
    and coalesce(history_day.points_feature_deel_hr, 0) >= 1 as is_org_churned_adopter_of_feature_deel_hr_day,
    coalesce(final.points_feature_deel_hr, 0) >= 1
    and coalesce(history_week.points_feature_deel_hr, 0) >= 1 as is_org_ongoing_adopter_of_feature_deel_hr_week,
    coalesce(final.points_feature_deel_hr, 0) >= 1
    and coalesce(history_week.points_feature_deel_hr, 0) = 0 as is_org_new_adopter_of_feature_deel_hr_week,
    coalesce(final.points_feature_deel_hr, 0) = 0
    and coalesce(history_week.points_feature_deel_hr, 0) >= 1 as is_org_churned_adopter_of_feature_deel_hr_week,
    coalesce(final.points_feature_deel_hr, 0) >= 1
    and coalesce(history_month.points_feature_deel_hr, 0) >= 1 as is_org_ongoing_adopter_of_feature_deel_hr_month,
    coalesce(final.points_feature_deel_hr, 0) >= 1
    and coalesce(history_month.points_feature_deel_hr, 0) = 0 as is_org_new_adopter_of_feature_deel_hr_month,
    coalesce(final.points_feature_deel_hr, 0) = 0
    and coalesce(history_month.points_feature_deel_hr, 0) >= 1 as is_org_churned_adopter_of_feature_deel_hr_month,
    --_feature_roles
    coalesce(final.points_feature_roles, 0) = 1 and coalesce(history_day.points_feature_roles, 0) = 1 as is_org_ongoing_adopter_of_feature_roles_day,
    coalesce(final.points_feature_roles, 0) = 1 and coalesce(history_day.points_feature_roles, 0) = 0 as is_org_new_adopter_of_feature_roles_day,
    coalesce(final.points_feature_roles, 0) = 0 and coalesce(history_day.points_feature_roles, 0) = 1 as is_org_churned_adopter_of_feature_roles_day,
    coalesce(final.points_feature_roles, 0) = 1
    and coalesce(history_week.points_feature_roles, 0) = 1 as is_org_ongoing_adopter_of_feature_roles_week,
    coalesce(final.points_feature_roles, 0) = 1 and coalesce(history_week.points_feature_roles, 0) = 0 as is_org_new_adopter_of_feature_roles_week,
    coalesce(final.points_feature_roles, 0) = 0
    and coalesce(history_week.points_feature_roles, 0) = 1 as is_org_churned_adopter_of_feature_roles_week,
    coalesce(final.points_feature_roles, 0) = 1
    and coalesce(history_month.points_feature_roles, 0) = 1 as is_org_ongoing_adopter_of_feature_roles_month,
    coalesce(final.points_feature_roles, 0) = 1 and coalesce(history_month.points_feature_roles, 0) = 0 as is_org_new_adopter_of_feature_roles_month,
    coalesce(final.points_feature_roles, 0) = 0
    and coalesce(history_month.points_feature_roles, 0) = 1 as is_org_churned_adopter_of_feature_roles_month,
    --_feature_equipment
    coalesce(final.points_feature_equipment, 0) = 1
    and coalesce(history_day.points_feature_equipment, 0) = 1 as is_org_ongoing_adopter_of_feature_equipment_day,
    coalesce(final.points_feature_equipment, 0) = 1
    and coalesce(history_day.points_feature_equipment, 0) = 0 as is_org_new_adopter_of_feature_equipment_day,
    coalesce(final.points_feature_equipment, 0) = 0
    and coalesce(history_day.points_feature_equipment, 0) = 1 as is_org_churned_adopter_of_feature_equipment_day,
    coalesce(final.points_feature_equipment, 0) = 1
    and coalesce(history_week.points_feature_equipment, 0) = 1 as is_org_ongoing_adopter_of_feature_equipment_week,
    coalesce(final.points_feature_equipment, 0) = 1
    and coalesce(history_week.points_feature_equipment, 0) = 0 as is_org_new_adopter_of_feature_equipment_week,
    coalesce(final.points_feature_equipment, 0) = 0
    and coalesce(history_week.points_feature_equipment, 0) = 1 as is_org_churned_adopter_of_feature_equipment_week,
    coalesce(final.points_feature_equipment, 0) = 1
    and coalesce(history_month.points_feature_equipment, 0) = 1 as is_org_ongoing_adopter_of_feature_equipment_month,
    coalesce(final.points_feature_equipment, 0) = 1
    and coalesce(history_month.points_feature_equipment, 0) = 0 as is_org_new_adopter_of_feature_equipment_month,
    coalesce(final.points_feature_equipment, 0) = 0
    and coalesce(history_month.points_feature_equipment, 0) = 1 as is_org_churned_adopter_of_feature_equipment_month,
    --_feature_autopay
    coalesce(final.points_feature_autopay, 0) = 1
    and coalesce(history_day.points_feature_autopay, 0) = 1 as is_org_ongoing_adopter_of_feature_autopay_day,
    coalesce(final.points_feature_autopay, 0) = 1
    and coalesce(history_day.points_feature_autopay, 0) = 0 as is_org_new_adopter_of_feature_autopay_day,
    coalesce(final.points_feature_autopay, 0) = 0
    and coalesce(history_day.points_feature_autopay, 0) = 1 as is_org_churned_adopter_of_feature_autopay_day,
    coalesce(final.points_feature_autopay, 0) = 1
    and coalesce(history_week.points_feature_autopay, 0) = 1 as is_org_ongoing_adopter_of_feature_autopay_week,
    coalesce(final.points_feature_autopay, 0) = 1
    and coalesce(history_week.points_feature_autopay, 0) = 0 as is_org_new_adopter_of_feature_autopay_week,
    coalesce(final.points_feature_autopay, 0) = 0
    and coalesce(history_week.points_feature_autopay, 0) = 1 as is_org_churned_adopter_of_feature_autopay_week,
    coalesce(final.points_feature_autopay, 0) = 1
    and coalesce(history_month.points_feature_autopay, 0) = 1 as is_org_ongoing_adopter_of_feature_autopay_month,
    coalesce(final.points_feature_autopay, 0) = 1
    and coalesce(history_month.points_feature_autopay, 0) = 0 as is_org_new_adopter_of_feature_autopay_month,
    coalesce(final.points_feature_autopay, 0) = 0
    and coalesce(history_month.points_feature_autopay, 0) = 1 as is_org_churned_adopter_of_feature_autopay_month,
    --_feature_documents
    coalesce(final.points_feature_documents, 0) = 1
    and coalesce(history_day.points_feature_documents, 0) = 1 as is_org_ongoing_adopter_of_feature_documents_day,
    coalesce(final.points_feature_documents, 0) = 1
    and coalesce(history_day.points_feature_documents, 0) = 0 as is_org_new_adopter_of_feature_documents_day,
    coalesce(final.points_feature_documents, 0) = 0
    and coalesce(history_day.points_feature_documents, 0) = 1 as is_org_churned_adopter_of_feature_documents_day,
    coalesce(final.points_feature_documents, 0) = 1
    and coalesce(history_week.points_feature_documents, 0) = 1 as is_org_ongoing_adopter_of_feature_documents_week,
    coalesce(final.points_feature_documents, 0) = 1
    and coalesce(history_week.points_feature_documents, 0) = 0 as is_org_new_adopter_of_feature_documents_week,
    coalesce(final.points_feature_documents, 0) = 0
    and coalesce(history_week.points_feature_documents, 0) = 1 as is_org_churned_adopter_of_feature_documents_week,
    coalesce(final.points_feature_documents, 0) = 1
    and coalesce(history_month.points_feature_documents, 0) = 1 as is_org_ongoing_adopter_of_feature_documents_month,
    coalesce(final.points_feature_documents, 0) = 1
    and coalesce(history_month.points_feature_documents, 0) = 0 as is_org_new_adopter_of_feature_documents_month,
    coalesce(final.points_feature_documents, 0) = 0
    and coalesce(history_month.points_feature_documents, 0) = 1 as is_org_churned_adopter_of_feature_documents_month,
    --_feature_travel_insurance
    coalesce(final.points_feature_travel_insurance, 0) = 1
    and coalesce(history_day.points_feature_travel_insurance, 0) = 1 as is_org_ongoing_adopter_of_feature_travel_insurance_day,
    coalesce(final.points_feature_travel_insurance, 0) = 1
    and coalesce(history_day.points_feature_travel_insurance, 0) = 0 as is_org_new_adopter_of_feature_travel_insurance_day,
    coalesce(final.points_feature_travel_insurance, 0) = 0
    and coalesce(history_day.points_feature_travel_insurance, 0) = 1 as is_org_churned_adopter_of_feature_travel_insurance_day,
    coalesce(final.points_feature_travel_insurance, 0) = 1
    and coalesce(history_week.points_feature_travel_insurance, 0) = 1 as is_org_ongoing_adopter_of_feature_travel_insurance_week,
    coalesce(final.points_feature_travel_insurance, 0) = 1
    and coalesce(history_week.points_feature_travel_insurance, 0) = 0 as is_org_new_adopter_of_feature_travel_insurance_week,
    coalesce(final.points_feature_travel_insurance, 0) = 0
    and coalesce(history_week.points_feature_travel_insurance, 0) = 1 as is_org_churned_adopter_of_feature_travel_insurance_week,
    coalesce(final.points_feature_travel_insurance, 0) = 1
    and coalesce(history_month.points_feature_travel_insurance, 0) = 1 as is_org_ongoing_adopter_of_feature_travel_insurance_month,
    coalesce(final.points_feature_travel_insurance, 0) = 1
    and coalesce(history_month.points_feature_travel_insurance, 0) = 0 as is_org_new_adopter_of_feature_travel_insurance_month,
    coalesce(final.points_feature_travel_insurance, 0) = 0
    and coalesce(history_month.points_feature_travel_insurance, 0) = 1 as is_org_churned_adopter_of_feature_travel_insurance_month,
    --_feature_background_check
    coalesce(final.points_feature_background_check, 0) = 1
    and coalesce(history_day.points_feature_background_check, 0) = 1 as is_org_ongoing_adopter_of_feature_background_check_day,
    coalesce(final.points_feature_background_check, 0) = 1
    and coalesce(history_day.points_feature_background_check, 0) = 0 as is_org_new_adopter_of_feature_background_check_day,
    coalesce(final.points_feature_background_check, 0) = 0
    and coalesce(history_day.points_feature_background_check, 0) = 1 as is_org_churned_adopter_of_feature_background_check_day,
    coalesce(final.points_feature_background_check, 0) = 1
    and coalesce(history_week.points_feature_background_check, 0) = 1 as is_org_ongoing_adopter_of_feature_background_check_week,
    coalesce(final.points_feature_background_check, 0) = 1
    and coalesce(history_week.points_feature_background_check, 0) = 0 as is_org_new_adopter_of_feature_background_check_week,
    coalesce(final.points_feature_background_check, 0) = 0
    and coalesce(history_week.points_feature_background_check, 0) = 1 as is_org_churned_adopter_of_feature_background_check_week,
    coalesce(final.points_feature_background_check, 0) = 1
    and coalesce(history_month.points_feature_background_check, 0) = 1 as is_org_ongoing_adopter_of_feature_background_check_month,
    coalesce(final.points_feature_background_check, 0) = 1
    and coalesce(history_month.points_feature_background_check, 0) = 0 as is_org_new_adopter_of_feature_background_check_month,
    coalesce(final.points_feature_background_check, 0) = 0
    and coalesce(history_month.points_feature_background_check, 0) = 1 as is_org_churned_adopter_of_feature_background_check_month,
    --_feature_expenses
    coalesce(final.points_feature_expenses, 0) = 1
    and coalesce(history_day.points_feature_expenses, 0) = 1 as is_org_ongoing_adopter_of_feature_expenses_day,
    coalesce(final.points_feature_expenses, 0) = 1
    and coalesce(history_day.points_feature_expenses, 0) = 0 as is_org_new_adopter_of_feature_expenses_day,
    coalesce(final.points_feature_expenses, 0) = 0
    and coalesce(history_day.points_feature_expenses, 0) = 1 as is_org_churned_adopter_of_feature_expenses_day,
    coalesce(final.points_feature_expenses, 0) = 1
    and coalesce(history_week.points_feature_expenses, 0) = 1 as is_org_ongoing_adopter_of_feature_expenses_week,
    coalesce(final.points_feature_expenses, 0) = 1
    and coalesce(history_week.points_feature_expenses, 0) = 0 as is_org_new_adopter_of_feature_expenses_week,
    coalesce(final.points_feature_expenses, 0) = 0
    and coalesce(history_week.points_feature_expenses, 0) = 1 as is_org_churned_adopter_of_feature_expenses_week,
    coalesce(final.points_feature_expenses, 0) = 1
    and coalesce(history_month.points_feature_expenses, 0) = 1 as is_org_ongoing_adopter_of_feature_expenses_month,
    coalesce(final.points_feature_expenses, 0) = 1
    and coalesce(history_month.points_feature_expenses, 0) = 0 as is_org_new_adopter_of_feature_expenses_month,
    coalesce(final.points_feature_expenses, 0) = 0
    and coalesce(history_month.points_feature_expenses, 0) = 1 as is_org_churned_adopter_of_feature_expenses_month,
    --_feature_equity
    coalesce(final.points_feature_equity, 0) = 1
    and coalesce(history_day.points_feature_equity, 0) = 1 as is_org_ongoing_adopter_of_feature_equity_day,
    coalesce(final.points_feature_equity, 0) = 1 and coalesce(history_day.points_feature_equity, 0) = 0 as is_org_new_adopter_of_feature_equity_day,
    coalesce(final.points_feature_equity, 0) = 0
    and coalesce(history_day.points_feature_equity, 0) = 1 as is_org_churned_adopter_of_feature_equity_day,
    coalesce(final.points_feature_equity, 0) = 1
    and coalesce(history_week.points_feature_equity, 0) = 1 as is_org_ongoing_adopter_of_feature_equity_week,
    coalesce(final.points_feature_equity, 0) = 1 and coalesce(history_week.points_feature_equity, 0) = 0 as is_org_new_adopter_of_feature_equity_week,
    coalesce(final.points_feature_equity, 0) = 0
    and coalesce(history_week.points_feature_equity, 0) = 1 as is_org_churned_adopter_of_feature_equity_week,
    coalesce(final.points_feature_equity, 0) = 1
    and coalesce(history_month.points_feature_equity, 0) = 1 as is_org_ongoing_adopter_of_feature_equity_month,
    coalesce(final.points_feature_equity, 0) = 1
    and coalesce(history_month.points_feature_equity, 0) = 0 as is_org_new_adopter_of_feature_equity_month,
    coalesce(final.points_feature_equity, 0) = 0
    and coalesce(history_month.points_feature_equity, 0) = 1 as is_org_churned_adopter_of_feature_equity_month,
    --_feature_time_off
    coalesce(final.points_feature_time_off, 0) = 1
    and coalesce(history_day.points_feature_time_off, 0) = 1 as is_org_ongoing_adopter_of_feature_time_off_day,
    coalesce(final.points_feature_time_off, 0) = 1
    and coalesce(history_day.points_feature_time_off, 0) = 0 as is_org_new_adopter_of_feature_time_off_day,
    coalesce(final.points_feature_time_off, 0) = 0
    and coalesce(history_day.points_feature_time_off, 0) = 1 as is_org_churned_adopter_of_feature_time_off_day,
    coalesce(final.points_feature_time_off, 0) = 1
    and coalesce(history_week.points_feature_time_off, 0) = 1 as is_org_ongoing_adopter_of_feature_time_off_week,
    coalesce(final.points_feature_time_off, 0) = 1
    and coalesce(history_week.points_feature_time_off, 0) = 0 as is_org_new_adopter_of_feature_time_off_week,
    coalesce(final.points_feature_time_off, 0) = 0
    and coalesce(history_week.points_feature_time_off, 0) = 1 as is_org_churned_adopter_of_feature_time_off_week,
    coalesce(final.points_feature_time_off, 0) = 1
    and coalesce(history_month.points_feature_time_off, 0) = 1 as is_org_ongoing_adopter_of_feature_time_off_month,
    coalesce(final.points_feature_time_off, 0) = 1
    and coalesce(history_month.points_feature_time_off, 0) = 0 as is_org_new_adopter_of_feature_time_off_month,
    coalesce(final.points_feature_time_off, 0) = 0
    and coalesce(history_month.points_feature_time_off, 0) = 1 as is_org_churned_adopter_of_feature_time_off_month,
    --_feature_custom_field
    coalesce(final.points_feature_custom_field, 0) = 1
    and coalesce(history_day.points_feature_custom_field, 0) = 1 as is_org_ongoing_adopter_of_feature_custom_field_day,
    coalesce(final.points_feature_custom_field, 0) = 1
    and coalesce(history_day.points_feature_custom_field, 0) = 0 as is_org_new_adopter_of_feature_custom_field_day,
    coalesce(final.points_feature_custom_field, 0) = 0
    and coalesce(history_day.points_feature_custom_field, 0) = 1 as is_org_churned_adopter_of_feature_custom_field_day,
    coalesce(final.points_feature_custom_field, 0) = 1
    and coalesce(history_week.points_feature_custom_field, 0) = 1 as is_org_ongoing_adopter_of_feature_custom_field_week,
    coalesce(final.points_feature_custom_field, 0) = 1
    and coalesce(history_week.points_feature_custom_field, 0) = 0 as is_org_new_adopter_of_feature_custom_field_week,
    coalesce(final.points_feature_custom_field, 0) = 0
    and coalesce(history_week.points_feature_custom_field, 0) = 1 as is_org_churned_adopter_of_feature_custom_field_week,
    coalesce(final.points_feature_custom_field, 0) = 1
    and coalesce(history_month.points_feature_custom_field, 0) = 1 as is_org_ongoing_adopter_of_feature_custom_field_month,
    coalesce(final.points_feature_custom_field, 0) = 1
    and coalesce(history_month.points_feature_custom_field, 0) = 0 as is_org_new_adopter_of_feature_custom_field_month,
    coalesce(final.points_feature_custom_field, 0) = 0
    and coalesce(history_month.points_feature_custom_field, 0) = 1 as is_org_churned_adopter_of_feature_custom_field_month,
    --_feature_benefits
    coalesce(final.points_feature_benefits, 0) = 1
    and coalesce(history_day.points_feature_benefits, 0) = 1 as is_org_ongoing_adopter_of_feature_benefits_day,
    coalesce(final.points_feature_benefits, 0) = 1
    and coalesce(history_day.points_feature_benefits, 0) = 0 as is_org_new_adopter_of_feature_benefits_day,
    coalesce(final.points_feature_benefits, 0) = 0
    and coalesce(history_day.points_feature_benefits, 0) = 1 as is_org_churned_adopter_of_feature_benefits_day,
    coalesce(final.points_feature_benefits, 0) = 1
    and coalesce(history_week.points_feature_benefits, 0) = 1 as is_org_ongoing_adopter_of_feature_benefits_week,
    coalesce(final.points_feature_benefits, 0) = 1
    and coalesce(history_week.points_feature_benefits, 0) = 0 as is_org_new_adopter_of_feature_benefits_week,
    coalesce(final.points_feature_benefits, 0) = 0
    and coalesce(history_week.points_feature_benefits, 0) = 1 as is_org_churned_adopter_of_feature_benefits_week,
    coalesce(final.points_feature_benefits, 0) = 1
    and coalesce(history_month.points_feature_benefits, 0) = 1 as is_org_ongoing_adopter_of_feature_benefits_month,
    coalesce(final.points_feature_benefits, 0) = 1
    and coalesce(history_month.points_feature_benefits, 0) = 0 as is_org_new_adopter_of_feature_benefits_month,
    coalesce(final.points_feature_benefits, 0) = 0
    and coalesce(history_month.points_feature_benefits, 0) = 1 as is_org_churned_adopter_of_feature_benefits_month,
    --_feature_misclassification_assessment
    coalesce(final.points_feature_misclassification_assessment, 0) = 1
    and coalesce(history_day.points_feature_misclassification_assessment, 0)
    = 1 as is_org_ongoing_adopter_of_feature_misclassification_assessment_day,
    coalesce(final.points_feature_misclassification_assessment, 0) = 1
    and coalesce(history_day.points_feature_misclassification_assessment, 0) = 0 as is_org_new_adopter_of_feature_misclassification_assessment_day,
    coalesce(final.points_feature_misclassification_assessment, 0) = 0
    and coalesce(history_day.points_feature_misclassification_assessment, 0)
    = 1 as is_org_churned_adopter_of_feature_misclassification_assessment_day,
    coalesce(final.points_feature_misclassification_assessment, 0) = 1
    and coalesce(history_week.points_feature_misclassification_assessment, 0)
    = 1 as is_org_ongoing_adopter_of_feature_misclassification_assessment_week,
    coalesce(final.points_feature_misclassification_assessment, 0) = 1
    and coalesce(history_week.points_feature_misclassification_assessment, 0) = 0 as is_org_new_adopter_of_feature_misclassification_assessment_week,
    coalesce(final.points_feature_misclassification_assessment, 0) = 0
    and coalesce(history_week.points_feature_misclassification_assessment, 0)
    = 1 as is_org_churned_adopter_of_feature_misclassification_assessment_week,
    coalesce(final.points_feature_misclassification_assessment, 0) = 1
    and coalesce(history_month.points_feature_misclassification_assessment, 0)
    = 1 as is_org_ongoing_adopter_of_feature_misclassification_assessment_month,
    coalesce(final.points_feature_misclassification_assessment, 0) = 1
    and coalesce(history_month.points_feature_misclassification_assessment, 0)
    = 0 as is_org_new_adopter_of_feature_misclassification_assessment_month,
    coalesce(final.points_feature_misclassification_assessment, 0) = 0
    and coalesce(history_month.points_feature_misclassification_assessment, 0)
    = 1 as is_org_churned_adopter_of_feature_misclassification_assessment_month,
    --_engagement_referral_closed
    coalesce(final.points_engagement_referral_closed, 0) = 1
    and coalesce(history_day.points_engagement_referral_closed, 0) = 1 as is_org_ongoing_adopter_of_engagement_referral_closed_day,
    coalesce(final.points_engagement_referral_closed, 0) = 1
    and coalesce(history_day.points_engagement_referral_closed, 0) = 0 as is_org_new_adopter_of_engagement_referral_closed_day,
    coalesce(final.points_engagement_referral_closed, 0) = 0
    and coalesce(history_day.points_engagement_referral_closed, 0) = 1 as is_org_churned_adopter_of_engagement_referral_closed_day,
    coalesce(final.points_engagement_referral_closed, 0) = 1
    and coalesce(history_week.points_engagement_referral_closed, 0) = 1 as is_org_ongoing_adopter_of_engagement_referral_closed_week,
    coalesce(final.points_engagement_referral_closed, 0) = 1
    and coalesce(history_week.points_engagement_referral_closed, 0) = 0 as is_org_new_adopter_of_engagement_referral_closed_week,
    coalesce(final.points_engagement_referral_closed, 0) = 0
    and coalesce(history_week.points_engagement_referral_closed, 0) = 1 as is_org_churned_adopter_of_engagement_referral_closed_week,
    coalesce(final.points_engagement_referral_closed, 0) = 1
    and coalesce(history_month.points_engagement_referral_closed, 0) = 1 as is_org_ongoing_adopter_of_engagement_referral_closed_month,
    coalesce(final.points_engagement_referral_closed, 0) = 1
    and coalesce(history_month.points_engagement_referral_closed, 0) = 0 as is_org_new_adopter_of_engagement_referral_closed_month,
    coalesce(final.points_engagement_referral_closed, 0) = 0
    and coalesce(history_month.points_engagement_referral_closed, 0) = 1 as is_org_churned_adopter_of_engagement_referral_closed_month,
    --_engagement_referral_made
    coalesce(final.points_engagement_referral_made, 0) = 1
    and coalesce(history_day.points_engagement_referral_made, 0) = 1 as is_org_ongoing_adopter_of_engagement_referral_made_day,
    coalesce(final.points_engagement_referral_made, 0) = 1
    and coalesce(history_day.points_engagement_referral_made, 0) = 0 as is_org_new_adopter_of_engagement_referral_made_day,
    coalesce(final.points_engagement_referral_made, 0) = 0
    and coalesce(history_day.points_engagement_referral_made, 0) = 1 as is_org_churned_adopter_of_engagement_referral_made_day,
    coalesce(final.points_engagement_referral_made, 0) = 1
    and coalesce(history_week.points_engagement_referral_made, 0) = 1 as is_org_ongoing_adopter_of_engagement_referral_made_week,
    coalesce(final.points_engagement_referral_made, 0) = 1
    and coalesce(history_week.points_engagement_referral_made, 0) = 0 as is_org_new_adopter_of_engagement_referral_made_week,
    coalesce(final.points_engagement_referral_made, 0) = 0
    and coalesce(history_week.points_engagement_referral_made, 0) = 1 as is_org_churned_adopter_of_engagement_referral_made_week,
    coalesce(final.points_engagement_referral_made, 0) = 1
    and coalesce(history_month.points_engagement_referral_made, 0) = 1 as is_org_ongoing_adopter_of_engagement_referral_made_month,
    coalesce(final.points_engagement_referral_made, 0) = 1
    and coalesce(history_month.points_engagement_referral_made, 0) = 0 as is_org_new_adopter_of_engagement_referral_made_month,
    coalesce(final.points_engagement_referral_made, 0) = 0
    and coalesce(history_month.points_engagement_referral_made, 0) = 1 as is_org_churned_adopter_of_engagement_referral_made_month,
    --_engagement_stakeholder_seniority_finance
    coalesce(final.points_engagement_stakeholder_seniority_finance, 0) = 1
    and coalesce(history_day.points_engagement_stakeholder_seniority_finance, 0)
    = 1 as is_org_ongoing_adopter_of_engagement_stakeholder_seniority_finance_day,
    coalesce(final.points_engagement_stakeholder_seniority_finance, 0) = 1
    and coalesce(history_day.points_engagement_stakeholder_seniority_finance, 0)
    = 0 as is_org_new_adopter_of_engagement_stakeholder_seniority_finance_day,
    coalesce(final.points_engagement_stakeholder_seniority_finance, 0) = 0
    and coalesce(history_day.points_engagement_stakeholder_seniority_finance, 0)
    = 1 as is_org_churned_adopter_of_engagement_stakeholder_seniority_finance_day,
    coalesce(final.points_engagement_stakeholder_seniority_finance, 0) = 1
    and coalesce(history_week.points_engagement_stakeholder_seniority_finance, 0)
    = 1 as is_org_ongoing_adopter_of_engagement_stakeholder_seniority_finance_week,
    coalesce(final.points_engagement_stakeholder_seniority_finance, 0) = 1
    and coalesce(history_week.points_engagement_stakeholder_seniority_finance, 0)
    = 0 as is_org_new_adopter_of_engagement_stakeholder_seniority_finance_week,
    coalesce(final.points_engagement_stakeholder_seniority_finance, 0) = 0
    and coalesce(history_week.points_engagement_stakeholder_seniority_finance, 0)
    = 1 as is_org_churned_adopter_of_engagement_stakeholder_seniority_finance_week,
    coalesce(final.points_engagement_stakeholder_seniority_finance, 0) = 1
    and coalesce(history_month.points_engagement_stakeholder_seniority_finance, 0)
    = 1 as is_org_ongoing_adopter_of_engagement_stakeholder_seniority_finance_month,
    coalesce(final.points_engagement_stakeholder_seniority_finance, 0) = 1
    and coalesce(history_month.points_engagement_stakeholder_seniority_finance, 0)
    = 0 as is_org_new_adopter_of_engagement_stakeholder_seniority_finance_month,
    coalesce(final.points_engagement_stakeholder_seniority_finance, 0) = 0
    and coalesce(history_month.points_engagement_stakeholder_seniority_finance, 0)
    = 1 as is_org_churned_adopter_of_engagement_stakeholder_seniority_finance_month,
    --_engagement_stakeholder_seniority_hr
    coalesce(final.points_engagement_stakeholder_seniority_hr, 0) = 1
    and coalesce(history_day.points_engagement_stakeholder_seniority_hr, 0) = 1 as is_org_ongoing_adopter_of_engagement_stakeholder_seniority_hr_day,
    coalesce(final.points_engagement_stakeholder_seniority_hr, 0) = 1
    and coalesce(history_day.points_engagement_stakeholder_seniority_hr, 0) = 0 as is_org_new_adopter_of_engagement_stakeholder_seniority_hr_day,
    coalesce(final.points_engagement_stakeholder_seniority_hr, 0) = 0
    and coalesce(history_day.points_engagement_stakeholder_seniority_hr, 0) = 1 as is_org_churned_adopter_of_engagement_stakeholder_seniority_hr_day,
    coalesce(final.points_engagement_stakeholder_seniority_hr, 0) = 1
    and coalesce(history_week.points_engagement_stakeholder_seniority_hr, 0)
    = 1 as is_org_ongoing_adopter_of_engagement_stakeholder_seniority_hr_week,
    coalesce(final.points_engagement_stakeholder_seniority_hr, 0) = 1
    and coalesce(history_week.points_engagement_stakeholder_seniority_hr, 0) = 0 as is_org_new_adopter_of_engagement_stakeholder_seniority_hr_week,
    coalesce(final.points_engagement_stakeholder_seniority_hr, 0) = 0
    and coalesce(history_week.points_engagement_stakeholder_seniority_hr, 0)
    = 1 as is_org_churned_adopter_of_engagement_stakeholder_seniority_hr_week,
    coalesce(final.points_engagement_stakeholder_seniority_hr, 0) = 1
    and coalesce(history_month.points_engagement_stakeholder_seniority_hr, 0)
    = 1 as is_org_ongoing_adopter_of_engagement_stakeholder_seniority_hr_month,
    coalesce(final.points_engagement_stakeholder_seniority_hr, 0) = 1
    and coalesce(history_month.points_engagement_stakeholder_seniority_hr, 0) = 0 as is_org_new_adopter_of_engagement_stakeholder_seniority_hr_month,
    coalesce(final.points_engagement_stakeholder_seniority_hr, 0) = 0
    and coalesce(history_month.points_engagement_stakeholder_seniority_hr, 0)
    = 1 as is_org_churned_adopter_of_engagement_stakeholder_seniority_hr_month,
    --_feature_deel_ai
    coalesce(final.points_feature_deel_ai, 0) = 1
    and coalesce(history_day.points_feature_deel_ai, 0) = 1 as is_org_ongoing_adopter_of_feature_deel_ai_day,
    coalesce(final.points_feature_deel_ai, 0) = 1
    and coalesce(history_day.points_feature_deel_ai, 0) = 0 as is_org_new_adopter_of_feature_deel_ai_day,
    coalesce(final.points_feature_deel_ai, 0) = 0
    and coalesce(history_day.points_feature_deel_ai, 0) = 1 as is_org_churned_adopter_of_feature_deel_ai_day,
    coalesce(final.points_feature_deel_ai, 0) = 1
    and coalesce(history_week.points_feature_deel_ai, 0) = 1 as is_org_ongoing_adopter_of_feature_deel_ai_week,
    coalesce(final.points_feature_deel_ai, 0) = 1
    and coalesce(history_week.points_feature_deel_ai, 0) = 0 as is_org_new_adopter_of_feature_deel_ai_week,
    coalesce(final.points_feature_deel_ai, 0) = 0
    and coalesce(history_week.points_feature_deel_ai, 0) = 1 as is_org_churned_adopter_of_feature_deel_ai_week,
    coalesce(final.points_feature_deel_ai, 0) = 1
    and coalesce(history_month.points_feature_deel_ai, 0) = 1 as is_org_ongoing_adopter_of_feature_deel_ai_month,
    coalesce(final.points_feature_deel_ai, 0) = 1
    and coalesce(history_month.points_feature_deel_ai, 0) = 0 as is_org_new_adopter_of_feature_deel_ai_month,
    coalesce(final.points_feature_deel_ai, 0) = 0
    and coalesce(history_month.points_feature_deel_ai, 0) = 1 as is_org_churned_adopter_of_feature_deel_ai_month,
    --_feature_peo_autopayroll
    coalesce(final.points_feature_peo_autopayroll, 0) >= 1
    and coalesce(history_day.points_feature_peo_autopayroll, 0) >= 1 as is_org_ongoing_adopter_of_feature_peo_autopayroll_day,
    coalesce(final.points_feature_peo_autopayroll, 0) >= 1
    and coalesce(history_day.points_feature_peo_autopayroll, 0) = 0 as is_org_new_adopter_of_feature_peo_autopayroll_day,
    coalesce(final.points_feature_peo_autopayroll, 0) = 0
    and coalesce(history_day.points_feature_peo_autopayroll, 0) >= 1 as is_org_churned_adopter_of_feature_peo_autopayroll_day,
    coalesce(final.points_feature_peo_autopayroll, 0) >= 1
    and coalesce(history_week.points_feature_peo_autopayroll, 0) >= 1 as is_org_ongoing_adopter_of_feature_peo_autopayroll_week,
    coalesce(final.points_feature_peo_autopayroll, 0) >= 1
    and coalesce(history_week.points_feature_peo_autopayroll, 0) = 0 as is_org_new_adopter_of_feature_peo_autopayroll_week,
    coalesce(final.points_feature_peo_autopayroll, 0) = 0
    and coalesce(history_week.points_feature_peo_autopayroll, 0) >= 1 as is_org_churned_adopter_of_feature_peo_autopayroll_week,
    coalesce(final.points_feature_peo_autopayroll, 0) >= 1
    and coalesce(history_month.points_feature_peo_autopayroll, 0) >= 1 as is_org_ongoing_adopter_of_feature_peo_autopayroll_month,
    coalesce(final.points_feature_peo_autopayroll, 0) >= 1
    and coalesce(history_month.points_feature_peo_autopayroll, 0) = 0 as is_org_new_adopter_of_feature_peo_autopayroll_month,
    coalesce(final.points_feature_peo_autopayroll, 0) = 0
    and coalesce(history_month.points_feature_peo_autopayroll, 0) >= 1 as is_org_churned_adopter_of_feature_peo_autopayroll_month,
    --_product_gp
    coalesce(final.points_product_gp, 0) = 1 and coalesce(history_day.points_product_gp, 0) = 1 as is_org_ongoing_adopter_of_product_gp_day,
    coalesce(final.points_product_gp, 0) = 1 and coalesce(history_day.points_product_gp, 0) = 0 as is_org_new_adopter_of_product_gp_day,
    coalesce(final.points_product_gp, 0) = 0 and coalesce(history_day.points_product_gp, 0) = 1 as is_org_churned_adopter_of_product_gp_day,
    coalesce(final.points_product_gp, 0) = 1 and coalesce(history_week.points_product_gp, 0) = 1 as is_org_ongoing_adopter_of_product_gp_week,
    coalesce(final.points_product_gp, 0) = 1 and coalesce(history_week.points_product_gp, 0) = 0 as is_org_new_adopter_of_product_gp_week,
    coalesce(final.points_product_gp, 0) = 0 and coalesce(history_week.points_product_gp, 0) = 1 as is_org_churned_adopter_of_product_gp_week,
    coalesce(final.points_product_gp, 0) = 1 and coalesce(history_month.points_product_gp, 0) = 1 as is_org_ongoing_adopter_of_product_gp_month,
    coalesce(final.points_product_gp, 0) = 1 and coalesce(history_month.points_product_gp, 0) = 0 as is_org_new_adopter_of_product_gp_month,
    coalesce(final.points_product_gp, 0) = 0 and coalesce(history_month.points_product_gp, 0) = 1 as is_org_churned_adopter_of_product_gp_month,
    --_product_eor
    coalesce(final.points_product_eor, 0) = 1 and coalesce(history_day.points_product_eor, 0) = 1 as is_org_ongoing_adopter_of_product_eor_day,
    coalesce(final.points_product_eor, 0) = 1 and coalesce(history_day.points_product_eor, 0) = 0 as is_org_new_adopter_of_product_eor_day,
    coalesce(final.points_product_eor, 0) = 0 and coalesce(history_day.points_product_eor, 0) = 1 as is_org_churned_adopter_of_product_eor_day,
    coalesce(final.points_product_eor, 0) = 1 and coalesce(history_week.points_product_eor, 0) = 1 as is_org_ongoing_adopter_of_product_eor_week,
    coalesce(final.points_product_eor, 0) = 1 and coalesce(history_week.points_product_eor, 0) = 0 as is_org_new_adopter_of_product_eor_week,
    coalesce(final.points_product_eor, 0) = 0 and coalesce(history_week.points_product_eor, 0) = 1 as is_org_churned_adopter_of_product_eor_week,
    coalesce(final.points_product_eor, 0) = 1 and coalesce(history_month.points_product_eor, 0) = 1 as is_org_ongoing_adopter_of_product_eor_month,
    coalesce(final.points_product_eor, 0) = 1 and coalesce(history_month.points_product_eor, 0) = 0 as is_org_new_adopter_of_product_eor_month,
    coalesce(final.points_product_eor, 0) = 0 and coalesce(history_month.points_product_eor, 0) = 1 as is_org_churned_adopter_of_product_eor_month,
    --_product_peo
    coalesce(final.points_product_peo, 0) = 1 and coalesce(history_day.points_product_peo, 0) = 1 as is_org_ongoing_adopter_of_product_peo_day,
    coalesce(final.points_product_peo, 0) = 1 and coalesce(history_day.points_product_peo, 0) = 0 as is_org_new_adopter_of_product_peo_day,
    coalesce(final.points_product_peo, 0) = 0 and coalesce(history_day.points_product_peo, 0) = 1 as is_org_churned_adopter_of_product_peo_day,
    coalesce(final.points_product_peo, 0) = 1 and coalesce(history_week.points_product_peo, 0) = 1 as is_org_ongoing_adopter_of_product_peo_week,
    coalesce(final.points_product_peo, 0) = 1 and coalesce(history_week.points_product_peo, 0) = 0 as is_org_new_adopter_of_product_peo_week,
    coalesce(final.points_product_peo, 0) = 0 and coalesce(history_week.points_product_peo, 0) = 1 as is_org_churned_adopter_of_product_peo_week,
    coalesce(final.points_product_peo, 0) = 1 and coalesce(history_month.points_product_peo, 0) = 1 as is_org_ongoing_adopter_of_product_peo_month,
    coalesce(final.points_product_peo, 0) = 1 and coalesce(history_month.points_product_peo, 0) = 0 as is_org_new_adopter_of_product_peo_month,
    coalesce(final.points_product_peo, 0) = 0 and coalesce(history_month.points_product_peo, 0) = 1 as is_org_churned_adopter_of_product_peo_month,
    --_product_ic
    coalesce(final.points_product_ic, 0) = 1 and coalesce(history_day.points_product_ic, 0) = 1 as is_org_ongoing_adopter_of_product_ic_day,
    coalesce(final.points_product_ic, 0) = 1 and coalesce(history_day.points_product_ic, 0) = 0 as is_org_new_adopter_of_product_ic_day,
    coalesce(final.points_product_ic, 0) = 0 and coalesce(history_day.points_product_ic, 0) = 1 as is_org_churned_adopter_of_product_ic_day,
    coalesce(final.points_product_ic, 0) = 1 and coalesce(history_week.points_product_ic, 0) = 1 as is_org_ongoing_adopter_of_product_ic_week,
    coalesce(final.points_product_ic, 0) = 1 and coalesce(history_week.points_product_ic, 0) = 0 as is_org_new_adopter_of_product_ic_week,
    coalesce(final.points_product_ic, 0) = 0 and coalesce(history_week.points_product_ic, 0) = 1 as is_org_churned_adopter_of_product_ic_week,
    coalesce(final.points_product_ic, 0) = 1 and coalesce(history_month.points_product_ic, 0) = 1 as is_org_ongoing_adopter_of_product_ic_month,
    coalesce(final.points_product_ic, 0) = 1 and coalesce(history_month.points_product_ic, 0) = 0 as is_org_new_adopter_of_product_ic_month,
    coalesce(final.points_product_ic, 0) = 0 and coalesce(history_month.points_product_ic, 0) = 1 as is_org_churned_adopter_of_product_ic_month,
    --_product_ic_shielded
    coalesce(final.points_product_ic_shielded, 0) = 1
    and coalesce(history_day.points_product_ic_shielded, 0) = 1 as is_org_ongoing_adopter_of_product_ic_shielded_day,
    coalesce(final.points_product_ic_shielded, 0) = 1
    and coalesce(history_day.points_product_ic_shielded, 0) = 0 as is_org_new_adopter_of_product_ic_shielded_day,
    coalesce(final.points_product_ic_shielded, 0) = 0
    and coalesce(history_day.points_product_ic_shielded, 0) = 1 as is_org_churned_adopter_of_product_ic_shielded_day,
    coalesce(final.points_product_ic_shielded, 0) = 1
    and coalesce(history_week.points_product_ic_shielded, 0) = 1 as is_org_ongoing_adopter_of_product_ic_shielded_week,
    coalesce(final.points_product_ic_shielded, 0) = 1
    and coalesce(history_week.points_product_ic_shielded, 0) = 0 as is_org_new_adopter_of_product_ic_shielded_week,
    coalesce(final.points_product_ic_shielded, 0) = 0
    and coalesce(history_week.points_product_ic_shielded, 0) = 1 as is_org_churned_adopter_of_product_ic_shielded_week,
    coalesce(final.points_product_ic_shielded, 0) = 1
    and coalesce(history_month.points_product_ic_shielded, 0) = 1 as is_org_ongoing_adopter_of_product_ic_shielded_month,
    coalesce(final.points_product_ic_shielded, 0) = 1
    and coalesce(history_month.points_product_ic_shielded, 0) = 0 as is_org_new_adopter_of_product_ic_shielded_month,
    coalesce(final.points_product_ic_shielded, 0) = 0
    and coalesce(history_month.points_product_ic_shielded, 0) = 1 as is_org_churned_adopter_of_product_ic_shielded_month,
    --_product_eor_with_mobility
    coalesce(final.points_product_eor_with_mobility, 0) = 1
    and coalesce(history_day.points_product_eor_with_mobility, 0) = 1 as is_org_ongoing_adopter_of_product_eor_with_mobility_day,
    coalesce(final.points_product_eor_with_mobility, 0) = 1
    and coalesce(history_day.points_product_eor_with_mobility, 0) = 0 as is_org_new_adopter_of_product_eor_with_mobility_day,
    coalesce(final.points_product_eor_with_mobility, 0) = 0
    and coalesce(history_day.points_product_eor_with_mobility, 0) = 1 as is_org_churned_adopter_of_product_eor_with_mobility_day,
    coalesce(final.points_product_eor_with_mobility, 0) = 1
    and coalesce(history_week.points_product_eor_with_mobility, 0) = 1 as is_org_ongoing_adopter_of_product_eor_with_mobility_week,
    coalesce(final.points_product_eor_with_mobility, 0) = 1
    and coalesce(history_week.points_product_eor_with_mobility, 0) = 0 as is_org_new_adopter_of_product_eor_with_mobility_week,
    coalesce(final.points_product_eor_with_mobility, 0) = 0
    and coalesce(history_week.points_product_eor_with_mobility, 0) = 1 as is_org_churned_adopter_of_product_eor_with_mobility_week,
    coalesce(final.points_product_eor_with_mobility, 0) = 1
    and coalesce(history_month.points_product_eor_with_mobility, 0) = 1 as is_org_ongoing_adopter_of_product_eor_with_mobility_month,
    coalesce(final.points_product_eor_with_mobility, 0) = 1
    and coalesce(history_month.points_product_eor_with_mobility, 0) = 0 as is_org_new_adopter_of_product_eor_with_mobility_month,
    coalesce(final.points_product_eor_with_mobility, 0) = 0
    and coalesce(history_month.points_product_eor_with_mobility, 0) = 1 as is_org_churned_adopter_of_product_eor_with_mobility_month,
    --_product_hourly_eor
    coalesce(final.points_product_hourly_eor, 0) = 1
    and coalesce(history_day.points_product_hourly_eor, 0) = 1 as is_org_ongoing_adopter_of_product_hourly_eor_day,
    coalesce(final.points_product_hourly_eor, 0) = 1
    and coalesce(history_day.points_product_hourly_eor, 0) = 0 as is_org_new_adopter_of_product_hourly_eor_day,
    coalesce(final.points_product_hourly_eor, 0) = 0
    and coalesce(history_day.points_product_hourly_eor, 0) = 1 as is_org_churned_adopter_of_product_hourly_eor_day,
    coalesce(final.points_product_hourly_eor, 0) = 1
    and coalesce(history_week.points_product_hourly_eor, 0) = 1 as is_org_ongoing_adopter_of_product_hourly_eor_week,
    coalesce(final.points_product_hourly_eor, 0) = 1
    and coalesce(history_week.points_product_hourly_eor, 0) = 0 as is_org_new_adopter_of_product_hourly_eor_week,
    coalesce(final.points_product_hourly_eor, 0) = 0
    and coalesce(history_week.points_product_hourly_eor, 0) = 1 as is_org_churned_adopter_of_product_hourly_eor_week,
    coalesce(final.points_product_hourly_eor, 0) = 1
    and coalesce(history_month.points_product_hourly_eor, 0) = 1 as is_org_ongoing_adopter_of_product_hourly_eor_month,
    coalesce(final.points_product_hourly_eor, 0) = 1
    and coalesce(history_month.points_product_hourly_eor, 0) = 0 as is_org_new_adopter_of_product_hourly_eor_month,
    coalesce(final.points_product_hourly_eor, 0) = 0
    and coalesce(history_month.points_product_hourly_eor, 0) = 1 as is_org_churned_adopter_of_product_hourly_eor_month,
    --_product_org_entities
    coalesce(final.points_product_org_entities, 0) = 1
    and coalesce(history_day.points_product_org_entities, 0) = 1 as is_org_ongoing_adopter_of_product_org_entities_day,
    coalesce(final.points_product_org_entities, 0) = 1
    and coalesce(history_day.points_product_org_entities, 0) = 0 as is_org_new_adopter_of_product_org_entities_day,
    coalesce(final.points_product_org_entities, 0) = 0
    and coalesce(history_day.points_product_org_entities, 0) = 1 as is_org_churned_adopter_of_product_org_entities_day,
    coalesce(final.points_product_org_entities, 0) = 1
    and coalesce(history_week.points_product_org_entities, 0) = 1 as is_org_ongoing_adopter_of_product_org_entities_week,
    coalesce(final.points_product_org_entities, 0) = 1
    and coalesce(history_week.points_product_org_entities, 0) = 0 as is_org_new_adopter_of_product_org_entities_week,
    coalesce(final.points_product_org_entities, 0) = 0
    and coalesce(history_week.points_product_org_entities, 0) = 1 as is_org_churned_adopter_of_product_org_entities_week,
    coalesce(final.points_product_org_entities, 0) = 1
    and coalesce(history_month.points_product_org_entities, 0) = 1 as is_org_ongoing_adopter_of_product_org_entities_month,
    coalesce(final.points_product_org_entities, 0) = 1
    and coalesce(history_month.points_product_org_entities, 0) = 0 as is_org_new_adopter_of_product_org_entities_month,
    coalesce(final.points_product_org_entities, 0) = 0
    and coalesce(history_month.points_product_org_entities, 0) = 1 as is_org_churned_adopter_of_product_org_entities_month,
    --_integration_ats
    coalesce(final.points_integration_ats, 0) = 1
    and coalesce(history_day.points_integration_ats, 0) = 1 as is_org_ongoing_adopter_of_integration_ats_day,
    coalesce(final.points_integration_ats, 0) = 1
    and coalesce(history_day.points_integration_ats, 0) = 0 as is_org_new_adopter_of_integration_ats_day,
    coalesce(final.points_integration_ats, 0) = 0
    and coalesce(history_day.points_integration_ats, 0) = 1 as is_org_churned_adopter_of_integration_ats_day,
    coalesce(final.points_integration_ats, 0) = 1
    and coalesce(history_week.points_integration_ats, 0) = 1 as is_org_ongoing_adopter_of_integration_ats_week,
    coalesce(final.points_integration_ats, 0) = 1
    and coalesce(history_week.points_integration_ats, 0) = 0 as is_org_new_adopter_of_integration_ats_week,
    coalesce(final.points_integration_ats, 0) = 0
    and coalesce(history_week.points_integration_ats, 0) = 1 as is_org_churned_adopter_of_integration_ats_week,
    coalesce(final.points_integration_ats, 0) = 1
    and coalesce(history_month.points_integration_ats, 0) = 1 as is_org_ongoing_adopter_of_integration_ats_month,
    coalesce(final.points_integration_ats, 0) = 1
    and coalesce(history_month.points_integration_ats, 0) = 0 as is_org_new_adopter_of_integration_ats_month,
    coalesce(final.points_integration_ats, 0) = 0
    and coalesce(history_month.points_integration_ats, 0) = 1 as is_org_churned_adopter_of_integration_ats_month,
    --_integration_bookkeeping
    coalesce(final.points_integration_bookkeeping, 0) = 1
    and coalesce(history_day.points_integration_bookkeeping, 0) = 1 as is_org_ongoing_adopter_of_integration_bookkeeping_day,
    coalesce(final.points_integration_bookkeeping, 0) = 1
    and coalesce(history_day.points_integration_bookkeeping, 0) = 0 as is_org_new_adopter_of_integration_bookkeeping_day,
    coalesce(final.points_integration_bookkeeping, 0) = 0
    and coalesce(history_day.points_integration_bookkeeping, 0) = 1 as is_org_churned_adopter_of_integration_bookkeeping_day,
    coalesce(final.points_integration_bookkeeping, 0) = 1
    and coalesce(history_week.points_integration_bookkeeping, 0) = 1 as is_org_ongoing_adopter_of_integration_bookkeeping_week,
    coalesce(final.points_integration_bookkeeping, 0) = 1
    and coalesce(history_week.points_integration_bookkeeping, 0) = 0 as is_org_new_adopter_of_integration_bookkeeping_week,
    coalesce(final.points_integration_bookkeeping, 0) = 0
    and coalesce(history_week.points_integration_bookkeeping, 0) = 1 as is_org_churned_adopter_of_integration_bookkeeping_week,
    coalesce(final.points_integration_bookkeeping, 0) = 1
    and coalesce(history_month.points_integration_bookkeeping, 0) = 1 as is_org_ongoing_adopter_of_integration_bookkeeping_month,
    coalesce(final.points_integration_bookkeeping, 0) = 1
    and coalesce(history_month.points_integration_bookkeeping, 0) = 0 as is_org_new_adopter_of_integration_bookkeeping_month,
    coalesce(final.points_integration_bookkeeping, 0) = 0
    and coalesce(history_month.points_integration_bookkeeping, 0) = 1 as is_org_churned_adopter_of_integration_bookkeeping_month,
    --_integration_calendar
    coalesce(final.points_integration_calendar, 0) = 1
    and coalesce(history_day.points_integration_calendar, 0) = 1 as is_org_ongoing_adopter_of_integration_calendar_day,
    coalesce(final.points_integration_calendar, 0) = 1
    and coalesce(history_day.points_integration_calendar, 0) = 0 as is_org_new_adopter_of_integration_calendar_day,
    coalesce(final.points_integration_calendar, 0) = 0
    and coalesce(history_day.points_integration_calendar, 0) = 1 as is_org_churned_adopter_of_integration_calendar_day,
    coalesce(final.points_integration_calendar, 0) = 1
    and coalesce(history_week.points_integration_calendar, 0) = 1 as is_org_ongoing_adopter_of_integration_calendar_week,
    coalesce(final.points_integration_calendar, 0) = 1
    and coalesce(history_week.points_integration_calendar, 0) = 0 as is_org_new_adopter_of_integration_calendar_week,
    coalesce(final.points_integration_calendar, 0) = 0
    and coalesce(history_week.points_integration_calendar, 0) = 1 as is_org_churned_adopter_of_integration_calendar_week,
    coalesce(final.points_integration_calendar, 0) = 1
    and coalesce(history_month.points_integration_calendar, 0) = 1 as is_org_ongoing_adopter_of_integration_calendar_month,
    coalesce(final.points_integration_calendar, 0) = 1
    and coalesce(history_month.points_integration_calendar, 0) = 0 as is_org_new_adopter_of_integration_calendar_month,
    coalesce(final.points_integration_calendar, 0) = 0
    and coalesce(history_month.points_integration_calendar, 0) = 1 as is_org_churned_adopter_of_integration_calendar_month,
    --_integration_company_communications
    coalesce(final.points_integration_company_communications, 0) = 1
    and coalesce(history_day.points_integration_company_communications, 0) = 1 as is_org_ongoing_adopter_of_integration_company_communications_day,
    coalesce(final.points_integration_company_communications, 0) = 1
    and coalesce(history_day.points_integration_company_communications, 0) = 0 as is_org_new_adopter_of_integration_company_communications_day,
    coalesce(final.points_integration_company_communications, 0) = 0
    and coalesce(history_day.points_integration_company_communications, 0) = 1 as is_org_churned_adopter_of_integration_company_communications_day,
    coalesce(final.points_integration_company_communications, 0) = 1
    and coalesce(history_week.points_integration_company_communications, 0) = 1 as is_org_ongoing_adopter_of_integration_company_communications_week,
    coalesce(final.points_integration_company_communications, 0) = 1
    and coalesce(history_week.points_integration_company_communications, 0) = 0 as is_org_new_adopter_of_integration_company_communications_week,
    coalesce(final.points_integration_company_communications, 0) = 0
    and coalesce(history_week.points_integration_company_communications, 0) = 1 as is_org_churned_adopter_of_integration_company_communications_week,
    coalesce(final.points_integration_company_communications, 0) = 1
    and coalesce(history_month.points_integration_company_communications, 0)
    = 1 as is_org_ongoing_adopter_of_integration_company_communications_month,
    coalesce(final.points_integration_company_communications, 0) = 1
    and coalesce(history_month.points_integration_company_communications, 0) = 0 as is_org_new_adopter_of_integration_company_communications_month,
    coalesce(final.points_integration_company_communications, 0) = 0
    and coalesce(history_month.points_integration_company_communications, 0)
    = 1 as is_org_churned_adopter_of_integration_company_communications_month,
    --_integration_expense_management
    coalesce(final.points_integration_expense_management, 0) = 1
    and coalesce(history_day.points_integration_expense_management, 0) = 1 as is_org_ongoing_adopter_of_integration_expense_management_day,
    coalesce(final.points_integration_expense_management, 0) = 1
    and coalesce(history_day.points_integration_expense_management, 0) = 0 as is_org_new_adopter_of_integration_expense_management_day,
    coalesce(final.points_integration_expense_management, 0) = 0
    and coalesce(history_day.points_integration_expense_management, 0) = 1 as is_org_churned_adopter_of_integration_expense_management_day,
    coalesce(final.points_integration_expense_management, 0) = 1
    and coalesce(history_week.points_integration_expense_management, 0) = 1 as is_org_ongoing_adopter_of_integration_expense_management_week,
    coalesce(final.points_integration_expense_management, 0) = 1
    and coalesce(history_week.points_integration_expense_management, 0) = 0 as is_org_new_adopter_of_integration_expense_management_week,
    coalesce(final.points_integration_expense_management, 0) = 0
    and coalesce(history_week.points_integration_expense_management, 0) = 1 as is_org_churned_adopter_of_integration_expense_management_week,
    coalesce(final.points_integration_expense_management, 0) = 1
    and coalesce(history_month.points_integration_expense_management, 0) = 1 as is_org_ongoing_adopter_of_integration_expense_management_month,
    coalesce(final.points_integration_expense_management, 0) = 1
    and coalesce(history_month.points_integration_expense_management, 0) = 0 as is_org_new_adopter_of_integration_expense_management_month,
    coalesce(final.points_integration_expense_management, 0) = 0
    and coalesce(history_month.points_integration_expense_management, 0) = 1 as is_org_churned_adopter_of_integration_expense_management_month,
    --_integration_hris
    coalesce(final.points_integration_hris, 0) = 1
    and coalesce(history_day.points_integration_hris, 0) = 1 as is_org_ongoing_adopter_of_integration_hris_day,
    coalesce(final.points_integration_hris, 0) = 1
    and coalesce(history_day.points_integration_hris, 0) = 0 as is_org_new_adopter_of_integration_hris_day,
    coalesce(final.points_integration_hris, 0) = 0
    and coalesce(history_day.points_integration_hris, 0) = 1 as is_org_churned_adopter_of_integration_hris_day,
    coalesce(final.points_integration_hris, 0) = 1
    and coalesce(history_week.points_integration_hris, 0) = 1 as is_org_ongoing_adopter_of_integration_hris_week,
    coalesce(final.points_integration_hris, 0) = 1
    and coalesce(history_week.points_integration_hris, 0) = 0 as is_org_new_adopter_of_integration_hris_week,
    coalesce(final.points_integration_hris, 0) = 0
    and coalesce(history_week.points_integration_hris, 0) = 1 as is_org_churned_adopter_of_integration_hris_week,
    coalesce(final.points_integration_hris, 0) = 1
    and coalesce(history_month.points_integration_hris, 0) = 1 as is_org_ongoing_adopter_of_integration_hris_month,
    coalesce(final.points_integration_hris, 0) = 1
    and coalesce(history_month.points_integration_hris, 0) = 0 as is_org_new_adopter_of_integration_hris_month,
    coalesce(final.points_integration_hris, 0) = 0
    and coalesce(history_month.points_integration_hris, 0) = 1 as is_org_churned_adopter_of_integration_hris_month,
    --_integration_deel_engage
    coalesce(final.points_integration_deel_engage, 0) = 1
    and coalesce(history_day.points_integration_deel_engage, 0) = 1 as is_org_ongoing_adopter_of_integration_deel_engage_day,
    coalesce(final.points_integration_deel_engage, 0) = 1
    and coalesce(history_day.points_integration_deel_engage, 0) = 0 as is_org_new_adopter_of_integration_deel_engage_day,
    coalesce(final.points_integration_deel_engage, 0) = 0
    and coalesce(history_day.points_integration_deel_engage, 0) = 1 as is_org_churned_adopter_of_integration_deel_engage_day,
    coalesce(final.points_integration_deel_engage, 0) = 1
    and coalesce(history_week.points_integration_deel_engage, 0) = 1 as is_org_ongoing_adopter_of_integration_deel_engage_week,
    coalesce(final.points_integration_deel_engage, 0) = 1
    and coalesce(history_week.points_integration_deel_engage, 0) = 0 as is_org_new_adopter_of_integration_deel_engage_week,
    coalesce(final.points_integration_deel_engage, 0) = 0
    and coalesce(history_week.points_integration_deel_engage, 0) = 1 as is_org_churned_adopter_of_integration_deel_engage_week,
    coalesce(final.points_integration_deel_engage, 0) = 1
    and coalesce(history_month.points_integration_deel_engage, 0) = 1 as is_org_ongoing_adopter_of_integration_deel_engage_month,
    coalesce(final.points_integration_deel_engage, 0) = 1
    and coalesce(history_month.points_integration_deel_engage, 0) = 0 as is_org_new_adopter_of_integration_deel_engage_month,
    coalesce(final.points_integration_deel_engage, 0) = 0
    and coalesce(history_month.points_integration_deel_engage, 0) = 1 as is_org_churned_adopter_of_integration_deel_engage_month,
    --_integration_sso
    coalesce(final.points_integration_sso, 0) = 1
    and coalesce(history_day.points_integration_sso, 0) = 1 as is_org_ongoing_adopter_of_integration_sso_day,
    coalesce(final.points_integration_sso, 0) = 1
    and coalesce(history_day.points_integration_sso, 0) = 0 as is_org_new_adopter_of_integration_sso_day,
    coalesce(final.points_integration_sso, 0) = 0
    and coalesce(history_day.points_integration_sso, 0) = 1 as is_org_churned_adopter_of_integration_sso_day,
    coalesce(final.points_integration_sso, 0) = 1
    and coalesce(history_week.points_integration_sso, 0) = 1 as is_org_ongoing_adopter_of_integration_sso_week,
    coalesce(final.points_integration_sso, 0) = 1
    and coalesce(history_week.points_integration_sso, 0) = 0 as is_org_new_adopter_of_integration_sso_week,
    coalesce(final.points_integration_sso, 0) = 0
    and coalesce(history_week.points_integration_sso, 0) = 1 as is_org_churned_adopter_of_integration_sso_week,
    coalesce(final.points_integration_sso, 0) = 1
    and coalesce(history_month.points_integration_sso, 0) = 1 as is_org_ongoing_adopter_of_integration_sso_month,
    coalesce(final.points_integration_sso, 0) = 1
    and coalesce(history_month.points_integration_sso, 0) = 0 as is_org_new_adopter_of_integration_sso_month,
    coalesce(final.points_integration_sso, 0) = 0
    and coalesce(history_month.points_integration_sso, 0) = 1 as is_org_churned_adopter_of_integration_sso_month,
    --_integration_equity
    coalesce(final.points_integration_equity, 0) = 1
    and coalesce(history_day.points_integration_equity, 0) = 1 as is_org_ongoing_adopter_of_integration_equity_day,
    coalesce(final.points_integration_equity, 0) = 1
    and coalesce(history_day.points_integration_equity, 0) = 0 as is_org_new_adopter_of_integration_equity_day,
    coalesce(final.points_integration_equity, 0) = 0
    and coalesce(history_day.points_integration_equity, 0) = 1 as is_org_churned_adopter_of_integration_equity_day,
    coalesce(final.points_integration_equity, 0) = 1
    and coalesce(history_week.points_integration_equity, 0) = 1 as is_org_ongoing_adopter_of_integration_equity_week,
    coalesce(final.points_integration_equity, 0) = 1
    and coalesce(history_week.points_integration_equity, 0) = 0 as is_org_new_adopter_of_integration_equity_week,
    coalesce(final.points_integration_equity, 0) = 0
    and coalesce(history_week.points_integration_equity, 0) = 1 as is_org_churned_adopter_of_integration_equity_week,
    coalesce(final.points_integration_equity, 0) = 1
    and coalesce(history_month.points_integration_equity, 0) = 1 as is_org_ongoing_adopter_of_integration_equity_month,
    coalesce(final.points_integration_equity, 0) = 1
    and coalesce(history_month.points_integration_equity, 0) = 0 as is_org_new_adopter_of_integration_equity_month,
    coalesce(final.points_integration_equity, 0) = 0
    and coalesce(history_month.points_integration_equity, 0) = 1 as is_org_churned_adopter_of_integration_equity_month,
    --_integration_time_tracking
    coalesce(final.points_integration_time_tracking, 0) = 1
    and coalesce(history_day.points_integration_time_tracking, 0) = 1 as is_org_ongoing_adopter_of_integration_time_tracking_day,
    coalesce(final.points_integration_time_tracking, 0) = 1
    and coalesce(history_day.points_integration_time_tracking, 0) = 0 as is_org_new_adopter_of_integration_time_tracking_day,
    coalesce(final.points_integration_time_tracking, 0) = 0
    and coalesce(history_day.points_integration_time_tracking, 0) = 1 as is_org_churned_adopter_of_integration_time_tracking_day,
    coalesce(final.points_integration_time_tracking, 0) = 1
    and coalesce(history_week.points_integration_time_tracking, 0) = 1 as is_org_ongoing_adopter_of_integration_time_tracking_week,
    coalesce(final.points_integration_time_tracking, 0) = 1
    and coalesce(history_week.points_integration_time_tracking, 0) = 0 as is_org_new_adopter_of_integration_time_tracking_week,
    coalesce(final.points_integration_time_tracking, 0) = 0
    and coalesce(history_week.points_integration_time_tracking, 0) = 1 as is_org_churned_adopter_of_integration_time_tracking_week,
    coalesce(final.points_integration_time_tracking, 0) = 1
    and coalesce(history_month.points_integration_time_tracking, 0) = 1 as is_org_ongoing_adopter_of_integration_time_tracking_month,
    coalesce(final.points_integration_time_tracking, 0) = 1
    and coalesce(history_month.points_integration_time_tracking, 0) = 0 as is_org_new_adopter_of_integration_time_tracking_month,
    coalesce(final.points_integration_time_tracking, 0) = 0
    and coalesce(history_month.points_integration_time_tracking, 0) = 1 as is_org_churned_adopter_of_integration_time_tracking_month,
    --_integration_API
    coalesce(final.points_integration_api, 0) = 1
    and coalesce(history_day.points_integration_api, 0) = 1 as is_org_ongoing_adopter_of_integration_api_day,
    coalesce(final.points_integration_api, 0) = 1
    and coalesce(history_day.points_integration_api, 0) = 0 as is_org_new_adopter_of_integration_api_day,
    coalesce(final.points_integration_api, 0) = 0
    and coalesce(history_day.points_integration_api, 0) = 1 as is_org_churned_adopter_of_integration_api_day,
    coalesce(final.points_integration_api, 0) = 1
    and coalesce(history_week.points_integration_api, 0) = 1 as is_org_ongoing_adopter_of_integration_api_week,
    coalesce(final.points_integration_api, 0) = 1
    and coalesce(history_week.points_integration_api, 0) = 0 as is_org_new_adopter_of_integration_api_week,
    coalesce(final.points_integration_api, 0) = 0
    and coalesce(history_week.points_integration_api, 0) = 1 as is_org_churned_adopter_of_integration_api_week,
    coalesce(final.points_integration_api, 0) = 1
    and coalesce(history_month.points_integration_api, 0) = 1 as is_org_ongoing_adopter_of_integration_api_month,
    coalesce(final.points_integration_api, 0) = 1
    and coalesce(history_month.points_integration_api, 0) = 0 as is_org_new_adopter_of_integration_api_month,
    coalesce(final.points_integration_api, 0) = 0
    and coalesce(history_month.points_integration_api, 0) = 1 as is_org_churned_adopter_of_integration_api_month

from final
    left join final as history_day
        on
            final.organization_id = history_day.organization_id
            and date_trunc('day', final.observed_at) - interval '1 day' = date_trunc('day', history_day.observed_at)
    left join final as history_week
        on
            final.organization_id = history_week.organization_id
            and date_trunc('day', final.observed_at) - interval '1 week'
            = date_trunc('day', history_week.observed_at)
    left join final as history_month
        on
            final.organization_id = history_month.organization_id
            and date_trunc('day', final.observed_at) - interval '1 month'
            = date_trunc('day', history_month.observed_at)
