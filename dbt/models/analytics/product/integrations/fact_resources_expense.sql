{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with expense_snapshot as (
    select *
    from {{ ref('stg_hr__resources') }}
    where type = 'expense'
),

integration_snapshot as (
    select *
    from {{ ref('stg_hr__integrations') }}
),

failed_sync as (
    select
        resource_id,
        false as is_synced_first,
        message as error_message
    from expense_snapshot
    where is_synced = false
),

final as (
    select distinct
        -- Primary key
        expense_snapshot.resource_id,

        -- Foreign keys
        expense_snapshot.reference as expensify_expense_id,
        expense_snapshot.hourly_report_id,
        expense_snapshot.employee_resource_id,
        integration_snapshot.organization_id,

        -- Strings
        failed_sync.error_message,
        expense_snapshot.type,
        -- Numerics
        -- Booleans
        expense_snapshot.is_synced as is_synced_now,
        coalesce(failed_sync.is_synced_first, expense_snapshot.is_synced) as is_synced_first,
        expense_snapshot._fivetran_deleted as is_deleted,

        -- Dates
        -- Timestamps
        expense_snapshot.created_at,
        case
            when expense_snapshot.is_synced = true and failed_sync.resource_id is null
                then expense_snapshot.created_at
            when expense_snapshot.is_synced = true and failed_sync.resource_id is not null
                then expense_snapshot.updated_at
        end as synced_at
    from expense_snapshot
    left join failed_sync
        on expense_snapshot.resource_id = failed_sync.resource_id
    left join integration_snapshot
        on expense_snapshot.integration_id = integration_snapshot.integration_id
    where expense_snapshot.dbt_valid_to is null
)

select *
from final
