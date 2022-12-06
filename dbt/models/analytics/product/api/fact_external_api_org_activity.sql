{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with api_logs as (
    select *
    from {{ ref('stg_data_dog__external_api_logs') }}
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
        count(api_logs.surrogate_key) as api_calls_count,
        -- Booleans
        true as is_org_using_api,

        -- Timestamps
        -- Dates
        date_trunc('month', api_logs.response_at) as activity_month
    from api_logs
    left join dim_org
        on api_logs.organization_id = dim_org.organization_id
    group by 1, 2, 5, 6
)

select *
from final
