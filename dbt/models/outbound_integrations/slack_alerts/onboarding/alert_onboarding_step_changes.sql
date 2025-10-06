-- alert_onboarding_step_changes.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],

) }}

with base as (
    select
        current_step,
        checklist_type,
        step_type,
        run_date,
        dense_rank() over (order by run_date desc) as version_order
    from {{ ref('int_onboarding_steps_daily') }}
),

latest as (
    select
        current_step,
        checklist_type,
        step_type
    from base
    where version_order = 1
    group by all
),

previous as (
    select
        current_step,
        checklist_type,
        step_type
    from base
    where version_order = 2
    group by all
),

added as (
    select
        'ADDED' as change_type,
        l.current_step,
        l.step_type
    from latest as l
        left join previous as p
            on l.current_step = p.current_step and l.checklist_type = p.checklist_type and l.step_type = p.step_type
    where p.current_step is null
),

removed as (
    select
        'REMOVED' as change_type,
        p.current_step,
        p.step_type
    from previous as p
        left join latest as l
            on p.current_step = l.current_step and p.checklist_type = l.checklist_type and p.step_type = l.step_type
    where l.current_step is null
)

select * from added
union all
select * from removed
