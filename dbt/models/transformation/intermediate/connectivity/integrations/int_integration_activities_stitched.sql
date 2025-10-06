-- int_integration_activities_stitched.sql

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily']
  )
}}

with stitched as (

    select *
    from {{ ref('int_integration_activities') }}
    union all
    select *
    from {{ ref('int_integration_sync_activities') }}

),

integration_activity as (

    select
        *,
        min(case when is_active = true then activity_month end)
            over (partition by integration_id) as first_active_month,
        max(case when is_active = true then activity_month end)
            over (partition by integration_id) as last_active_month
    from stitched
    /* keeping only rows after first_active_month */
    qualify activity_month >= first_active_month

),

final as (

    select
        pk,
        integration_id,
        organization_id,
        integration_name,
        integration_category,
        integration_built_by,
        integration_managed_by,
        build_method,
        is_active,
        is_sync_based_integration,
        is_hris_gp_synced,
        is_hris_non_gp_synced,
        activity_month,
        monthly_first_sync_date,
        first_active_month,
        last_active_month,
        deleted_month
    from integration_activity

)

select *
from final
