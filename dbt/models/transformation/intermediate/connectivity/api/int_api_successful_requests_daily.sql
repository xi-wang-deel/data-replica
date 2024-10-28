-- int_api_successful_requests_daily.sql

{{ config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

-- active orgs using API per day
with successful_api_requests as (

    select distinct
        request_id,
        organization_id,
        worker_id,
        resource,
        method,
        api_version,
        request_type,
        requested_at,

        date_trunc('day', requested_at) as activity_date,
        date_trunc('month', requested_at) as activity_month,
        count(distinct case when resource = 'gp' then worker_id end)
            over (partition by activity_month, organization_id)
            as count_monthly_distinct_gp_worker_id,
        count(distinct worker_id)
            over (partition by activity_month, organization_id)
            as count_monthly_distinct_worker_id

    from {{ ref('int_api_logs_unioned') }}
    where
        is_success = true
        and method in ('post', 'patch', 'delete', 'put', 'get')
        and request_type in ('direct', 'indirect')

),

aggregated as (

    select
        activity_date,
        activity_month,
        organization_id,
        resource,
        api_version,
        request_type,

        --count worker id
        count_monthly_distinct_worker_id,
        count_monthly_distinct_gp_worker_id,

        count(iff(method = 'post', request_id, null)) as count_post,
        count(iff(method = 'patch', request_id, null)) as count_patch,
        count(iff(method = 'delete', request_id, null)) as count_delete,
        count(iff(method = 'put', request_id, null)) as count_put,
        count(iff(method = 'get', request_id, null)) as count_get,

        -- has at least one write activity or get has >= 4 in a month is considered active
        sum(count_post + count_patch + count_delete + count_put) over (partition by activity_month, organization_id) as org_monthly_write_counts,
        sum(count_get) over (partition by activity_month, organization_id) as org_monthly_get_counts,
        iff(org_monthly_write_counts >= 1 or org_monthly_get_counts >= 4, true, false) as is_org_monthly_active,


        --GP api specific
        sum(case when resource = 'gp' then count_post + count_patch + count_delete + count_put end)
            over (partition by activity_month, organization_id)
            as org_monthly_gp_write_counts,
        sum(case when resource = 'gp' then count_get end) over (partition by activity_month, organization_id) as org_monthly_gp_get_counts,
        iff(org_monthly_gp_write_counts >= 1 or org_monthly_gp_get_counts >= 4, true, false) as is_org_monthly_using_gp_endpoint,


        --resource info
        array_to_string(
            array_sort(array_unique_agg(resource) over (partition by activity_month, organization_id), true), ' , '
        ) as monthly_unique_resource_used_array,

        array_size(array_unique_agg(resource) over (partition by activity_month, organization_id)) as monthly_unique_resource_used_count

    from successful_api_requests

    {{ dbt_utils.group_by(8) }} -- noqa

),

final as (

    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['activity_date', 'organization_id', 'resource', 'api_version', 'request_type']) }} as pk,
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

    from aggregated

)

select *
from final
