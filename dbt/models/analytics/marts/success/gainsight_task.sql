-- gainsight_task

{{
  config(
    materialized = 'view',
    schema = 'customer_success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['gainsight']
  )
}}

with gainsight_task as (
    select *
    from {{ ref('int_gainsight_task') }}
),

final as (
    select
        -- IDs
        task_id,
        cta_id,
        playbook_task_id,
        parent_id,
        playbook_id,

        -- Strings
        task_name,
        description,
        entity_type,
        task_type,
        task_priority,
        task_status,
        over_due_type,
        source,
        close_source,
        csm_pulse,

        -- Numbers
        days_past_due_date,
        display_order,

        -- Booleans
        is_created,
        is_open,
        is_due,
        is_overdue,
        is_closed,

        -- Dates
        start_date,
        due_date,
        original_due_date,
        created_date,

        -- Timestamps
        updated_at,
        created_at

    from gainsight_task
)

select *
from final
