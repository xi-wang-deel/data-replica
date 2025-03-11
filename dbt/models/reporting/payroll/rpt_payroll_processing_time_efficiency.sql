-- rpt_payroll_processing_time_efficiency.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['bi_daily']
) }}

with agg_ps as (
    select
        payroll_event_external_id as payroll_event_id,
        count(distinct payslip_id) as count_payslips_published

    from {{ ref('fact_payslips') }}
    where payslip_status = 'published'
    group by all
),

prm_ag as (
    select distinct
        pc.payroll_event_id,
        pc.cycle_start_date,
        pc.cycle_end_date,
        pc.payroll_legal_entity_id,
        ea.assigned_user_id,
        ea.assigned_role,
        ea.assigned_full_name,
        ea.assigned_email


    from {{ ref('fact_payroll_cycles') }} as pc
        left join {{ ref('int_entity_assignments_activity') }} as ea
            on
                pc.payroll_legal_entity_id = ea.legal_entity_id
                and pc.cycle_end_date = ea.calendar_activity_date
                and ea.assigned_role in ('Payroll Team Lead', 'PRM')
),

agg_table as (
    select
        p.payroll_event_id,
        p.cycle_start_date,
        p.cycle_end_date,
        pc.payroll_event_type,
        pc.cycle_type,
        coalesce(pc.vendor = 'PAYSPACE', false) as is_native_engine,
        pc.first_payroll_submitted_at,
        pc.expected_payroll_publishing_date,
        pc.first_payroll_published_at,
        pc.first_payslip_published_at,
        datediff(day, pc.first_payroll_submitted_at, pc.expected_payroll_publishing_date) as expected_time_to_process_payroll,
        datediff(day, pc.first_payroll_submitted_at, pc.first_payroll_published_at) as actual_time_to_process_payroll,
        ps.count_payslips_published,
        count(distinct case when p.assigned_role = 'PRM' then p.assigned_user_id end) as count_prm_working,
        ps.count_payslips_published / nullif(count(distinct case when p.assigned_role = 'PRM' then p.assigned_user_id end), 0) as payslips_per_prm
    from prm_ag as p
        left join {{ ref('fact_payroll_cycles') }} as pc
            on p.payroll_event_id = pc.payroll_event_id
        left join agg_ps as ps
            on p.payroll_event_id = ps.payroll_event_id
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['p.payroll_event_id','p.assigned_user_id']) }} as unique_key,
        p.payroll_event_id,
        p.cycle_start_date,
        p.cycle_end_date,
        p.payroll_legal_entity_id,
        p.assigned_user_id,
        p.assigned_role,
        p.assigned_full_name,
        p.assigned_email,
        a.cycle_type,
        a.payroll_event_type,
        a.is_native_engine,
        a.expected_time_to_process_payroll,
        a.actual_time_to_process_payroll,
        a.count_payslips_published,
        a.count_prm_working,
        a.payslips_per_prm

    from prm_ag as p
        left join agg_table as a
            on p.payroll_event_id = a.payroll_event_id
    where
        p.cycle_end_date < current_date()
        and p.assigned_role = 'Payroll Team Lead'
)

select *
from final
