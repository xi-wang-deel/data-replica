{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with integrations as (
    select *
    from {{ ref('int_accounting_hr_sso_integrations_unioned') }}
),

final as (
    select
        -- IDs
        surrogate_key as integration_surrogate_key,
        integration_id,
        creator_profile_id,
        organization_id,

        -- Strings
        type,
        status,
        category,

        -- Numerics
        timediff(minute, created_at, activated_at) as time_to_activation_minute,

        -- Booleans
        iff(
            date_trunc('month', created_at) = date_trunc('month', activated_at),
            true,
            false
        ) as is_activated_same_month,

        -- Dates
        -- Timestamps
        created_at,
        deleted_at,
        activated_at
        -- Semi-structured data
    from integrations
)

select *
from final
