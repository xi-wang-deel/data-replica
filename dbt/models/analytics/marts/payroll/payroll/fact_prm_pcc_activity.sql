-- fact_prm_pcc_activity.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with dim_date as (
    select distinct date as date
    from {{ ref('dim_date') }}
    where date <= current_date()
),

pcc as (
    select
        unique_key as task_unique_id,
        task_template_id,
        task_name,
        task_due_at,
        completed_by,
        completed_by_email,
        completed_by_name,
        action_source,
        task_completed_at

    from {{ ref('fact_pcc_tasks') }}
    where task_completed_at is not null
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['dim_date.date', 'task_unique_id']) }} as unique_key,
        dim_date.date,
        pcc.*
    from dim_date
        inner join pcc
            on dim_date.date between pcc.task_completed_at and current_date()
)

select * from final
