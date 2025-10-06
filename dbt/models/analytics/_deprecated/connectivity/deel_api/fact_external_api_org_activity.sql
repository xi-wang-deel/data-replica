{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"],
    enabled = false
) }}

-- DEPRECATED: DO NOT USE!
with api_logs as (
    select *
    from {{ ref('int_datadog_external_api_logs') }}
),

dim_org as (
    select *
    from {{ ref('dim_organization') }}
),

final as (
    select
        -- IDs
        api_logs.organization_id,

        -- Strings
        dim_org.name as organization_name,
        listagg(distinct api_logs.resource, ', ') as resource_list,

        -- Numerics
        count(api_logs.request_id) as api_calls_count,
        -- Booleans
        true as is_org_using_api,
        count(iff(api_logs.raw_endpoint like '/rest/v1/engage%', api_logs.request_id, null)) > 0 as is_org_using_api_deel_engage,
        count(iff(not api_logs.raw_endpoint like '/rest/v1/engage%', api_logs.request_id, null)) > 0 as is_org_using_api_not_deel_engage,

        -- Timestamps
        -- Dates
        date_trunc('month', api_logs.requested_at) as activity_month
    from api_logs
        left join dim_org
            on api_logs.organization_id = dim_org.organization_id
    group by 1, 2, 5, 8
)

select *
from final
