{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with resource_snapshot as (
    select *
    from {{ ref('stg_hr__resources') }}
    where type = 'candidate'
),

integration_snapshot as (
    select *
    from {{ ref('stg_hr__integrations') }}
),

fact_draft_contracts as (
    select *
    from {{ ref('fact_draft_contracts') }}
),

fact_contracts as (
    select *
    from {{ ref('fact_contracts') }}
),

failed_sync as (
    select
        resource_id,
        false as is_synced_first,
        message as error_message
    from resource_snapshot
    where is_synced = false
),

final as (
    select distinct
        -- Primary key
        resource_snapshot.resource_id,

        -- Foreign keys
        resource_snapshot.reference as draft_contract_id,
        fact_contracts.contract_id as contract_id,
        integration_snapshot.organization_id,

        -- Strings
        resource_snapshot.type as resource_type,
        integration_snapshot.type as integration_type,
        fact_draft_contracts.contract_type as draft_contract_type,
        case
            when fact_contracts.is_active_now = true
                then 'active'
            when fact_contracts.is_active_now = false
                then 'inactive'
            else 'draft'
        end as draft_contract_status,
        -- Numerics
        -- Booleans
        resource_snapshot.is_synced as is_synced_now,
        coalesce(failed_sync.is_synced_first, resource_snapshot.is_synced) as is_synced_first,
        resource_snapshot._fivetran_deleted as is_deleted,

        -- Dates
        -- Timestamps
        resource_snapshot.created_at,
        case
            when resource_snapshot.is_synced = true and failed_sync.resource_id is null
                then resource_snapshot.created_at
            when resource_snapshot.is_synced = true and failed_sync.resource_id is not null
                then resource_snapshot.updated_at
        end as synced_at
    from resource_snapshot
    left join failed_sync
        on resource_snapshot.resource_id = failed_sync.resource_id
    left join integration_snapshot
        on resource_snapshot.integration_id = integration_snapshot.integration_id
    left join fact_draft_contracts
        on resource_snapshot.reference = fact_draft_contracts.draft_contract_id::string
    left join fact_contracts
        on fact_draft_contracts.contract_id::string = fact_contracts.contract_id::string
    where resource_snapshot.dbt_valid_to is null
)

select *
from final