{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with expense_resources as (
    select *
    from {{ ref('stg_deel_hr__resources') }}
    where type = 'expense'
),

expense_integrations as (
    select *
    from {{ ref('stg_deel_hr__integrations') }}
),

first_failed_sync as (
    select
        resource_id,
        false as is_synced_first,
        message as error_message
    from expense_resources
    where is_synced = false
    qualify rank() over (partition by resource_id order by dbt_valid_from asc) = 1
),

final as (
    select distinct
        -- Primary key
        expense_resources.resource_id,

        -- Foreign keys
        expense_resources.reference as expensify_expense_id,
        expense_resources.hourly_report_id,
        expense_resources.employee_resource_id,
        expense_integrations.organization_id,

        -- Strings
        first_failed_sync.error_message,
        expense_resources.type,
        -- Numerics
        -- Booleans
        expense_resources.is_synced as is_synced_now,
        coalesce(first_failed_sync.is_synced_first, expense_resources.is_synced) as is_synced_first,
        expense_resources._fivetran_deleted as is_deleted,

        -- Dates
        -- Timestamps
        expense_resources.created_at,
        case
            when expense_resources.is_synced = true and first_failed_sync.resource_id is null
                then expense_resources.created_at
            when expense_resources.is_synced = true and first_failed_sync.resource_id is not null
                then expense_resources.updated_at
        end as synced_at
    from expense_resources
    left join first_failed_sync
        on expense_resources.resource_id = first_failed_sync.resource_id
    left join expense_integrations
        on expense_resources.integration_id = expense_integrations.integration_id
    where expense_resources.dbt_valid_to is null
)

select *
from final
