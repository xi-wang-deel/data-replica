-- fact_api_org_daily_activity.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

with final as (

    select
        pk,
        organization_id,

        -- Strings
        resource,
        api_version,
        request_type,

        -- Numerics
        count_post,
        count_patch,
        count_delete,
        count_put,
        count_get,
        org_monthly_write_counts,
        org_monthly_get_counts,
        count_monthly_distinct_worker_id,
        count_monthly_distinct_gp_worker_id,
        org_monthly_gp_write_counts,
        org_monthly_gp_get_counts,
        monthly_unique_resource_used_count,

        -- Booleans
        is_org_monthly_active,
        is_org_monthly_using_gp_endpoint,

        -- Dates
        activity_date,

        -- Timestamps
        -- Semi-structured
        monthly_unique_resource_used_array
    from {{ ref('int_api_successful_requests_daily') }}

)

select *
from final
