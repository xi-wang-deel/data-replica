-- rpt_payroll_processing_time_spent_per_cycle.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['bi_daily']
) }}

with ms_task as (
    select
        pt.payroll_event_id,
        pc.payroll_event_type,
        en.legal_entity_name,
        pc.payroll_legal_entity_id,
        pc.payroll_legal_entity_country_code,
        pc.experience_type,
        pc.cycle_start_date,
        pc.cycle_end_date,
        pc.last_payroll_submitted_at,
        case
            when pt.task_name = 'Generate Deel G2N' then '1. Generate Deel G2N'
            when pt.task_name = 'Upload payslips' then '2. Upload payslips'
            when pt.task_name = 'Publish payroll package for client review' then '3. Publish payroll package for client review'
            when pt.task_name = 'Payroll package client review' then '4. Payroll package client approval'
        end as task_name_ed,
        pt.task_template_id,
        pc.payroll_current_version,
        pt.task_completed_at


    from {{ ref('fact_pcc_tasks') }} as pt
        left join {{ ref('fact_payroll_cycles') }} as pc
            on pt.payroll_event_id = pc.payroll_event_id
        left join {{ ref('dim_legal_entity') }} as en
            on pc.payroll_legal_entity_id = en.legal_entity_id
    where
        pc.experience_type in ('GP')
        and pc.first_payroll_submitted_at is not null
        -- we are only measuring efficiency of regular cycles at this time
        and pc.payroll_event_type = 'REGULAR'
        and pt.task_template_id in (10, 3000, 19, 29)
        -- this is the first full month that we launched PCC for GP
        and pc.cycle_start_date >= '2024-03-01'
        -- to filter our incomplete cycle
        and pc.cycle_end_date < current_date()
),

prev_task as (
    select
        *,
        lag(task_name_ed) over (
            partition by payroll_event_id
            order by task_name_ed
        ) as previous_completed_task_name,
        lag(task_completed_at) over (
            partition by payroll_event_id
            order by task_name_ed
        ) as previous_completed_task_at

    from ms_task
),

gp_final as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(['payroll_event_id','task_template_id']) }} as unique_key,
        case
            when task_name_ed = '1. Generate Deel G2N' then datediff(hour, last_payroll_submitted_at, task_completed_at)
            else
                datediff(hour, previous_completed_task_at, task_completed_at)
        end as time_to_complete_hours,
        case
            when task_name_ed = '1. Generate Deel G2N' then datediff(day, last_payroll_submitted_at, task_completed_at)
            else
                datediff(day, previous_completed_task_at, task_completed_at)
        end as time_to_complete_days
    from prev_task
    order by payroll_event_id asc, task_name_ed asc
),

eor_ms_task as (
    select
        pt.payroll_event_id,
        pc.payroll_event_type,
        en.legal_entity_name,
        pc.payroll_legal_entity_id,
        pc.payroll_legal_entity_country_code,
        pc.experience_type,
        pc.cycle_start_date,
        pc.cycle_end_date,
        pc.last_payroll_submitted_at,
        case
            when pt.task_name = 'Payroll Report' then '0. Payroll Report'
            when pt.task_name = 'Generate Deel G2N' then '1. Generate Deel G2N'
            when pt.task_name in ('Upload Payslips', 'Upload payslips') then '2. Upload Payslips'
            when pt.task_name = 'Generate Net Salary Payout Package' then '3. Generate Net Salary Payout Package'
        --    when pt.task_name = 'Publish Payslips to employees' then '5. Publish Payslips to employees'
        end as task_name_ed,
        pt.task_template_id,
        pc.payroll_current_version,
        pt.task_completed_at


    from {{ ref('fact_pcc_tasks') }} as pt
        left join {{ ref('fact_payroll_cycles') }} as pc
            on pt.payroll_event_id = pc.payroll_event_id
        left join {{ ref('dim_legal_entity') }} as en
            on pc.payroll_legal_entity_id = en.legal_entity_id
    where
        1 = 1
        and pc.experience_type in ('EOR')
        and pc.payroll_event_type = 'REGULAR'
        and pt.task_template_id in (308, 317, 319, 3000, 325)
        -- this is the first full month that we launched PCC for EOR
        and pc.cycle_start_date >= '2024-05-01'
        and pc.cycle_end_date < current_date()
),

eor_prev_task as (
    select
        *,
        lag(task_name_ed) over (
            partition by payroll_event_id
            order by task_name_ed
        ) as previous_completed_task_name,
        lag(task_completed_at) over (
            partition by payroll_event_id
            order by task_name_ed
        ) as previous_completed_task_at

    from eor_ms_task
),

eor_final as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(['payroll_event_id','task_template_id']) }} as unique_key,
        datediff(hour, previous_completed_task_at, task_completed_at)
            as time_to_complete_hours,
        datediff(day, previous_completed_task_at, task_completed_at)
            as time_to_complete_days
    from eor_prev_task
    where task_name_ed != '0. Payroll Report'
    order by payroll_event_id asc, task_name_ed asc
),


final as (
    select *
    from eor_final
    union all
    select *
    from gp_final
)

select *
from final
