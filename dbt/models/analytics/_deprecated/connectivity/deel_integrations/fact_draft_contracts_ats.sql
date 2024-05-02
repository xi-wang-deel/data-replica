{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"],
    enabled = false
) }}

-- DEPRECATED: DO NOT USE
with draft_contracts as (
    select *
    from {{ ref('fact_draft_contracts') }}
),

ats_resrouces as (
    select *
    from {{ ref('fact_resources_ats') }}
),

integration_activity as (
    select *
    from {{ ref('fact_integrations_activity') }}
    where category = 'ats'
),

final as (
    select
        -- Primary Key
        draft_contracts.draft_contract_id,
        -- Foreign Keys
        draft_contracts.contract_id,
        draft_contracts.organization_id,
        -- Strings
        draft_contracts.contract_type,
        -- Numerics
        -- Booleans
        iff(ats_resrouces.draft_contract_id is null, false, true) as is_via_integration,
        iff(integration_activity.organization_id is null, false, true) as has_active_ats_integration,
        -- Dates
        -- Timestamps
        draft_contracts.created_at,
        draft_contracts.deleted_at
        -- Semi-structured data
    from draft_contracts
        left join ats_resrouces
            on draft_contracts.draft_contract_id::string = ats_resrouces.draft_contract_id
        left join integration_activity
            on
                date_trunc('day', draft_contracts.created_at) = date_trunc('day', integration_activity.date)
                and draft_contracts.organization_id = integration_activity.organization_id
)

select *
from final
