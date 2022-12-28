{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with acc_resources as (
    select *
    from {{ ref('stg_deel_accounting__resources') }}
),

acc_integrations as (
    select *
    from {{ ref('stg_deel_accounting__integrations') }}
),

failed_sync as (
    select
        resource_id,
        false as is_synced_first
    from acc_resources
    where is_synced = false
),

final as (
    select distinct
        -- Primary key
        acc_resources.resource_id,

        -- Foreign keys
        acc_resources.invoice_id,
        acc_integrations.organization_id,

        -- Strings
        acc_resources.type as resource_type,
        acc_resources.module as plugin_module,
        acc_integrations.type as integration_type,

        -- Numerics
        -- Booleans
        acc_resources.is_synced as is_synced_now,
        coalesce(failed_sync.is_synced_first, acc_resources.is_synced) as is_synced_first,
        acc_resources._fivetran_deleted as is_deleted,

        -- Datess
        -- Timestamps
        acc_resources.created_at,
        case
            when acc_resources.is_synced = true and failed_sync.resource_id is null
                then acc_resources.created_at
            when acc_resources.is_synced = true and failed_sync.resource_id is not null
                then acc_resources.updated_at
        end as synced_at
    from acc_resources
    left join failed_sync
        on acc_resources.resource_id = failed_sync.resource_id
    left join acc_integrations
        on acc_resources.integration_id = acc_integrations.integration_id
    where acc_resources.dbt_valid_to is null
)

select *
from final