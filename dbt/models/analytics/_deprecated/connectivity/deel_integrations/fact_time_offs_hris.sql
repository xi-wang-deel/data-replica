{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"],
    enabled = false
) }}

-- DEPRECATED: DO NOT USE!
with time_offs_flagged as (
    select *
    from {{ ref('int_eor_time_offs_time_off_resources_joined') }}
),

time_off_integrations as (
    select *
    from {{ ref('fact_integrations_activity') }}
    where is_time_off_plugin_enabled = true
),

base_eor_contracts as (
    select *
    from {{ ref('base_eor_contracts') }}
),

fact_contracts as (
    select *
    from {{ ref('int_contracts') }}
),

final as (
    select
        -- IDs
        time_offs_flagged.eor_time_off_id,
        time_offs_flagged.resource_id,
        fact_contracts.organization_id,

        -- Strings
        -- Numerics
        -- Booleans
        time_offs_flagged.is_via_integration,
        iff(time_off_integrations.organization_id is null, false, true) as has_active_time_off_integration,

        -- Dates
        -- Timestamps
        time_offs_flagged.created_at

    from time_offs_flagged
        left join base_eor_contracts
            on time_offs_flagged.eor_contract_id = base_eor_contracts.eor_contract_id
        left join fact_contracts
            on base_eor_contracts.contract_id = fact_contracts.contract_id
        left join time_off_integrations
            on
                date_trunc('day', time_offs_flagged.created_at) = date_trunc('day', time_off_integrations.date)
                and fact_contracts.organization_id = time_off_integrations.organization_id
)

select *
from final
