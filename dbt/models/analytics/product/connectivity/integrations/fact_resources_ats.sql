{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with hr_resources as (
    select *
    from {{ ref('stg_deel_hr__resources') }}
    where type = 'candidate'
),

hr_integrations as (
    select *
    from {{ ref('stg_deel_hr__integrations') }}
),

fact_draft_contracts as (
    select *
    from {{ ref('fact_draft_contracts') }}
),

fact_contracts as (
    select *
    from {{ ref('fact_contracts') }}
),

first_failed_sync as (
    select
        resource_id,
        false as is_synced_first,
        message as error_message
    from hr_resources
    where is_synced = false
    qualify rank() over (partition by resource_id order by dbt_valid_from asc) = 1
),

final as (
    select distinct
        -- Primary key
        hr_resources.resource_id,

        -- Foreign keys
        hr_resources.reference as draft_contract_id,
        fact_contracts.contract_id as contract_id,
        hr_integrations.organization_id,

        -- Strings
        hr_resources.type as resource_type,
        hr_integrations.type as integration_type,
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
        hr_resources.is_synced as is_synced_now,
        coalesce(first_failed_sync.is_synced_first, hr_resources.is_synced) as is_synced_first,
        hr_resources._fivetran_deleted as is_deleted,

        -- Dates
        -- Timestamps
        hr_resources.created_at,
        case
            when hr_resources.is_synced = true and first_failed_sync.resource_id is null
                then hr_resources.created_at
            when hr_resources.is_synced = true and first_failed_sync.resource_id is not null
                then hr_resources.updated_at
        end as synced_at
    from hr_resources
    left join first_failed_sync
        on hr_resources.resource_id = first_failed_sync.resource_id
    left join hr_integrations
        on hr_resources.integration_id = hr_integrations.integration_id
    left join fact_draft_contracts
        on hr_resources.reference = fact_draft_contracts.draft_contract_id::string
    left join fact_contracts
        on fact_draft_contracts.contract_id::string = fact_contracts.contract_id::string
    where hr_resources.dbt_valid_to is null
)

select *
from final