-- metrics_deelhr__bu_product_org_daily

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['daily', 'core']
  )
}}


with final as (
    select
        unique_key,
        reporting_month,
        organization_id,
        business_unit,
        primary_product_code,
        monthly_sum_features_used,
        is_first_time_using_workflows,
        has_retained_workflow_from_previous_month,
        is_workflow_returning_after_gap,
        is_workflow_inactive_since_two_months_ago,
        is_first_time_using_custom_reports,
        has_retained_custom_report_from_previous_month,
        is_custom_report_returning_after_gap,
        is_custom_report_inactive_since_two_months_ago
    from {{ ref('int_organization_deelhr_monthly') }}
)

select * from final
