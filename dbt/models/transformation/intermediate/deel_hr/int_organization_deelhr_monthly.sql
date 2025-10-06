-- int_organization_deelhr_monthly

{{
  config(
    materialized = 'table',
    schema = 'deel_hr',
    unique_key = 'unique_key',
    tags = ['daily']
  )
}}

with organization_daily_stats as ( -- import for data points on organization level
    select *
    from {{ ref('int_organization_deelhr_daily') }}
),

organization_monthly_agg as ( -- aggregate data points on organization level to monthly level
    select
        date_trunc(month, reporting_date) as reporting_month,
        organization_id,
        business_unit,
        primary_product_code,
        max(case when is_custom_fields_used_on_date then 1 else 0 end)
        + max(case when are_direct_employees_onboarded_on_date then 1 else 0 end)
        + max(case when are_direct_employees_offboarded_on_date then 1 else 0 end)
        + max(case when are_direct_employees_offboarded_on_date then 1 else 0 end)
        + max(case when is_workflow_used_on_date then 1 else 0 end)
        + max(case when is_custom_data_reports_used_on_date then 1 else 0 end)
        + max(case when is_dashboards_used_on_date then 1 else 0 end)
        + max(case when are_direct_employees_logged_in_on_date then 1 else 0 end)
        + max(case when is_time_offs_used_on_date then 1 else 0 end)
        + max(case when is_org_chart_used_on_date then 1 else 0 end)
        + max(case when is_mass_edits_used_on_date then 1 else 0 end) as monthly_sum_features_used,
        sum(count_workflows_used) as count_workflows_used,
        sum(count_custom_data_reports) as count_custom_data_reports

    from organization_daily_stats
    group by 1, 2, 3, 4
),

lookback_windows as (
    select
        reporting_month,
        organization_id,
        business_unit,
        primary_product_code,
        monthly_sum_features_used,
        coalesce(row_number() over (
            partition by organization_id
            order by reporting_month asc
        ) = 1 and count_workflows_used > 0, false) as is_first_time_using_workflows,
        coalesce(lag(count_workflows_used, 1) over (
            partition by organization_id
            order by reporting_month
        ) > 0 and count_workflows_used > 0, false) as has_retained_workflow_from_previous_month,
        coalesce(lag(count_workflows_used, 1) over (
            partition by organization_id
            order by reporting_month
        ) = 0 and count_workflows_used > 0, false) as is_workflow_returning_after_gap,
        coalesce(max(count_workflows_used) over (
            partition by organization_id
            order by reporting_month
            rows between unbounded preceding and 2 preceding
        ) > 0 and count_workflows_used = 0, false) as is_workflow_inactive_since_two_months_ago,

        coalesce(row_number() over (
            partition by organization_id
            order by reporting_month asc
        ) = 1 and count_custom_data_reports > 0, false) as is_first_time_using_custom_reports,
        coalesce(lag(count_custom_data_reports, 1) over (
            partition by organization_id
            order by reporting_month
        ) > 0 and count_custom_data_reports > 0, false) as has_retained_custom_report_from_previous_month,
        coalesce(lag(count_custom_data_reports, 1) over (
            partition by organization_id
            order by reporting_month
        ) = 0 and count_custom_data_reports > 0, false) as is_custom_report_returning_after_gap,
        coalesce(max(count_custom_data_reports) over (
            partition by organization_id
            order by reporting_month
            rows between unbounded preceding and 2 preceding
        ) > 0 and count_custom_data_reports = 0, false) as is_custom_report_inactive_since_two_months_ago
    from organization_monthly_agg
),

plugin_revenues as (
    select
        organization_id,
        revenue_month,
        package_type,
        total_seats as plugin_total_seats,
        engage_bundle_invoiced_user_count,
        has_engage_and_plugins,
        has_more_active_plugin_than_engage_users,
        total_revenue_deel_plugins_mrr_in_usd,
        total_revenue_deel_engage_mrr_in_usd

    from {{ ref('int_deel_hr_plugin_revenue_monthly') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['lw.reporting_month', 'lw.organization_id', 'lw.business_unit', 'lw.primary_product_code']) }}
            as unique_key,
        lw.*,
        pr.* exclude (organization_id, revenue_month)

    from lookback_windows as lw
        left join plugin_revenues as pr
            on
                lw.organization_id = pr.organization_id
                and lw.reporting_month = pr.revenue_month
)

select * from final
