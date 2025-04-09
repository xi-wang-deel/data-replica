-- fact_ops_workbench_task_notes

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops_workbench',
    tags = ['hourly']
) }}

with final as (

    select
        -- IDs
        task_note_id,
        task_id,
        created_by_user_id,
        organization_id,

        -- Strings
        task_note,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        task_note_created_at,
        task_note_updated_at
    from {{ ref('stg_deel_ops_workbench__ops_workbench_task_notes') }}

)

select *
from final
