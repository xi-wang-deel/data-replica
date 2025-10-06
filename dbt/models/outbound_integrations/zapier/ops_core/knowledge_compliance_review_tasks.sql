-- knowledge_compliance_review_tasks.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zapier',
    tags = ['daily']
) }}

with fact_ops_workbench_tasks as (

    select *
    from {{ ref('fact_ops_workbench_tasks') }}

),

final as (

    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key([
            'tasks.source_id',
            'tasks.assigned_at',
            'tasks.assignee_email'
        ]) }} as knowledge_compliance_review_tasks_id,

        -- IDs
        tasks.source_id,

        -- Strings
        tasks.assignee_email,
        tasks.admin_link,

        -- Numerics


        -- Booleans
        tasks.is_breached_sla,

        -- Dates


        -- Timestamps
        tasks.assigned_at,

        -- Semi-structured data
        tasks.custom_fields_details

        -- Other


    from fact_ops_workbench_tasks as tasks
    where
        tasks.task_type_name = 'Knowledge - Compliance Review'
    group by all

)

select *
from final
