-- peo_no_reply_email_task.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zapier',
    tags = ['daily']
) }}

with fact_ops_workbench_tasks as (
    select *
    from {{ ref('fact_ops_workbench_tasks') }}
),

fact_ops_workbench_custom_fields as (
    select *
    from {{ ref('fact_ops_workbench_custom_fields') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['tasks.task_id', 'fields.custom_field_name']) }} as peo_no_reply_email_task_id,
        tasks.task_id,

        -- Strings
        tasks.task_type_name,
        tasks.name,
        tasks.status,
        fields.custom_value,
        fields.custom_field_name

    from fact_ops_workbench_tasks as tasks
        left join fact_ops_workbench_custom_fields as fields
            on tasks.task_id = fields.task_id
    where
        tasks.task_type_name = 'GSC PRM - PEO Injury reporting Kit Set Up'
    group by all
)

select *
from final
