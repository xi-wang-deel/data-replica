-- int_api_successful_requests_daily.sql

{{ config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

with successful_api_requests as (

    select
        request_id,
        organization_id,
        worker_id,
        resource,
        method,
        api_version,
        request_type,
        requested_at,
        date_trunc('day', requested_at) as activity_date,
        date_trunc('month', requested_at) as activity_month
    from {{ ref('int_api_logs_unioned') }}
    where
        is_success = true
        and method in ('post', 'patch', 'delete', 'put', 'get')
        and request_type in ('direct', 'indirect')

),

monthly_worker_counts as ( -- Compute monthly worker counts

    select
        activity_month,
        organization_id,
        count(distinct worker_id) as count_monthly_distinct_worker_id,
        count(distinct case when resource = 'gp' then worker_id end) as count_monthly_distinct_gp_worker_id
    from successful_api_requests
    group by 1, 2

),

daily_write_counts as ( -- Compute daily API method counts

    select
        activity_date,
        activity_month,
        organization_id,
        resource,
        api_version,
        request_type,
        sum(iff(method = 'post', 1, 0)) as count_post,
        sum(iff(method = 'patch', 1, 0)) as count_patch,
        sum(iff(method = 'delete', 1, 0)) as count_delete,
        sum(iff(method = 'put', 1, 0)) as count_put,
        sum(iff(method = 'get', 1, 0)) as count_get
    from successful_api_requests
    {{ dbt_utils.group_by(6) }} -- noqa

),


monthly_write_counts as ( -- Compute monthly write counts for "Active Org" checks

    select
        activity_month,
        organization_id,
        sum(count_post + count_patch + count_delete + count_put) as org_monthly_write_counts,
        sum(count_get) as org_monthly_get_counts
    from daily_write_counts
    group by 1, 2

),

monthly_gp_write_counts as ( -- Compute GP API-specific metrics

    select
        activity_month,
        organization_id,
        sum(case when resource = 'gp' then count_post + count_patch + count_delete + count_put end) as org_monthly_gp_write_counts,
        sum(case when resource = 'gp' then count_get end) as org_monthly_gp_get_counts
    from daily_write_counts
    where resource = 'gp'
    group by 1, 2

),

monthly_resource_usage as ( -- Compute unique resources per month
    select
        activity_month,
        organization_id,
        array_to_string(array_sort(array_unique_agg(resource)), ' , ') as monthly_unique_resource_used_array,
        array_size(array_unique_agg(resource)) as monthly_unique_resource_used_count
    from successful_api_requests
    group by 1, 2
),

aggregated as ( -- aggregate data by joining daily & monthly metrics

    select
        d.activity_date,
        d.activity_month,
        d.organization_id,
        d.resource,
        d.api_version,
        d.request_type,

        -- Per-Day Counts
        d.count_post,
        d.count_patch,
        d.count_delete,
        d.count_put,
        d.count_get,

        -- Monthly Aggregated Metrics
        mwc.count_monthly_distinct_worker_id,
        mwc.count_monthly_distinct_gp_worker_id,
        mw.org_monthly_write_counts,
        mw.org_monthly_get_counts,

        -- GP API-Specific Metrics
        mgp.org_monthly_gp_write_counts,
        mgp.org_monthly_gp_get_counts,
        iff(mgp.org_monthly_gp_write_counts >= 1 or mgp.org_monthly_gp_get_counts >= 4, true, false) as is_org_monthly_using_gp_endpoint,

        -- Monthly Active Org Flag
        iff(mw.org_monthly_write_counts >= 1 or mw.org_monthly_get_counts >= 4, true, false) as is_org_monthly_active,

        -- Monthly Resource Usage
        mru.monthly_unique_resource_used_array,
        mru.monthly_unique_resource_used_count

    from daily_write_counts as d
        left join monthly_worker_counts as mwc on d.activity_month = mwc.activity_month and d.organization_id = mwc.organization_id
        left join monthly_write_counts as mw on d.activity_month = mw.activity_month and d.organization_id = mw.organization_id
        left join monthly_gp_write_counts as mgp on d.activity_month = mgp.activity_month and d.organization_id = mgp.organization_id
        left join monthly_resource_usage as mru on d.activity_month = mru.activity_month and d.organization_id = mru.organization_id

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
        org_monthly_gp_write_counts,
        org_monthly_gp_get_counts,
        count_monthly_distinct_worker_id,
        count_monthly_distinct_gp_worker_id,
        monthly_unique_resource_used_count,

        -- Booleans
        is_org_monthly_active,
        is_org_monthly_using_gp_endpoint,

        -- Dates
        activity_date,

        -- Semi-structured
        monthly_unique_resource_used_array

    from aggregated

)

select *
from final
