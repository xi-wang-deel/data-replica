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
        api_logs.request_id,
        api_logs.user_id,
        api_logs.organization_id,
        api_logs.profile_id,
        api_logs.oauth_client_id,
        api_logs.resource_id,

        -- Strings
        dim_org.name as organization_name,
        api_logs.base_url,
        api_logs.raw_endpoint,
        api_logs.method,
        api_logs.resource,

        -- Numerics
        api_logs.status_code,
        api_logs.resource_amount,

        -- Booleans
        api_logs.is_success,

        -- Timestamps
        api_logs.requested_at,
        api_logs.response_at
    from api_logs
        left join dim_org
            on api_logs.organization_id = dim_org.organization_id
)

select *
from final
