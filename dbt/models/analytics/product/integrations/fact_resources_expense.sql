{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with expense_snapshot as (
    select *
    from {{ ref('stg_hr__resources_expense') }}
),

failed_sync as (
    select *
    from expense_snapshot
    qualify count(distinct is_synced) over (partition by resource_id) > 1
),

resync as (
    select
        resource_id,
        false as is_synced_first,
        min(updated_at) over (partition by resource_id) as synced_at
    from failed_sync
    where is_synced = true
),

final as (
    select
        -- Primary key
        expense_snapshot.resource_id,

        -- Foreign keys
        expense_snapshot.expensify_expense_id,
        expense_snapshot.hourly_report_id,
        expense_snapshot.employee_resource_id,

        -- Strings
        expense_snapshot.error_message,
        -- Numerics
        -- Booleans
        expense_snapshot.is_synced as is_synced_now,
        coalesce(resync.is_synced_first, expense_snapshot.is_synced) as is_synced_first,
        expense_snapshot._fivetran_deleted as is_deleted,

        -- Dates
        -- Timestamps
        expense_snapshot.created_at,
        coalesce(resync.synced_at, expense_snapshot.created_at) as synced_at
    from expense_snapshot
    left join resync
        on expense_snapshot.resource_id = resync.resource_id
    where expense_snapshot.dbt_valid_to is null
)

select *
from final
