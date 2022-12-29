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

first_failed_sync as (
    select
        resource_id,
        false as is_synced_first
    from acc_resources
    where is_synced = false
    qualify rank() over (partition by resource_id order by dbt_valid_from asc) = 1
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
        coalesce(first_failed_sync.is_synced_first, acc_resources.is_synced) as is_synced_first,
        acc_resources._fivetran_deleted as is_deleted,

        -- Datess
        -- Timestamps
        acc_resources.created_at,
        case
            when acc_resources.is_synced = true and first_failed_sync.resource_id is null
                then acc_resources.created_at
            when acc_resources.is_synced = true and first_failed_sync.resource_id is not null
                then acc_resources.updated_at
        end as synced_at
    from acc_resources
    left join first_failed_sync
        on acc_resources.resource_id = first_failed_sync.resource_id
    left join acc_integrations
        on acc_resources.integration_id = acc_integrations.integration_id
    where acc_resources.dbt_valid_to is null
)

select *
from final