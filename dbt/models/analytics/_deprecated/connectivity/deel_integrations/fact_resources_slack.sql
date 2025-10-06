-- fact_resources_slack.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly'],
    enabled = false
) }}

-- DEPRECATED: DO NOT USE!
with current_resources as (
    select *
    from {{ ref('stg_deel_hr__resources') }}
),

hris_integrations as (
    select *
    from {{ ref('int_hr_integrations') }}
    where category = 'company communications'
),

final as (
    select distinct
        -- Primary key
        current_resources.resource_id,

        -- Foreign keys
        hris_integrations.organization_id,
        current_resources.integration_id,

        -- Strings
        current_resources.type as resource_type,
        hris_integrations.type as integration_type,

        -- Numerics

        -- Booleans
        current_resources.is_synced as is_synced_now,
        coalesce(current_resources.type = 'employee' and current_resources.is_synced = true, false) as is_worker_synced,
        current_resources._fivetran_deleted as is_deleted,

        -- Dates
        -- Timestamps
        current_resources.created_at
    from current_resources
        left join hris_integrations
            on current_resources.integration_id = hris_integrations.integration_id
)

select *
from final
