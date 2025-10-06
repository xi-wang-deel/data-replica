-- fact_entity_implementation_tasks.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'implementation_task_id',
    tags = ['hourly']
) }}

with gp_enabled_date as (
    select
        payroll_legal_entity_id,
        first_payroll_setting_created_at as gp_enabled_at
    from {{ ref('int_payroll_entities_enriched') }}
),

final as (
    select
        implementation_tasks.implementation_task_id,
        implementation_tasks.legal_entity_id,
        implementation_steps.type as task_type,
        implementation_tasks.status as task_status,
        implementation_tasks.due_at as task_due_at,
        implementation_tasks.completed_at as task_completed_at,
        gp_enabled_date.gp_enabled_at,
        datediff('hours', gp_enabled_date.gp_enabled_at, implementation_tasks.completed_at) as task_leadtime_hours
    from
        {{ ref('stg_deel_public__implementation_tasks') }} as implementation_tasks
        left join {{ ref('stg_deel_public__implementation_steps') }} as implementation_steps
            on implementation_tasks.implementation_step_id = implementation_steps.implementation_step_id
        left join gp_enabled_date
            on implementation_tasks.legal_entity_id = gp_enabled_date.payroll_legal_entity_id
)

select *
from final
