-- int_organization_deelhr_monthly

{{
  config(
    materialized = 'table',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['daily', 'core']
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
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,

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
        + max(case when is_mass_edits_used_on_date then 1 else 0 end) as monthly_sum_features_used

    from organization_daily_stats
    group by 1, 2, 3, 4
),

final as (
    select
        unique_key,
        reporting_month,
        organization_id,
        business_unit,
        primary_product_code,
        monthly_sum_features_used
    from organization_monthly_agg
)

select * from final
