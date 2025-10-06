-- rpt_payroll_processing_time_spent_per_cycle.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['bi_daily']
) }}

with
active_contracts as (
    select
        date_trunc(month, cycle_start_date) as activity_month,
        experience_type,
        payroll_legal_entity_country_code,
        count(distinct contract_oid) as country_active_contracts
    from {{ ref('int_payroll_processing') }}
    where experience_type in ('GP', 'EOR')
    group by all
),

amp_events as (
    select
        payroll_event_id,
        max(to_timestamp_tz(event_at)) as last_client_report_download_at
    from {{ ref('int_amplitude_events_internal') }}
    where event_type = 'Cycles - Client payroll report'
    group by payroll_event_id
),

/* -------------------- GP -------------------- */
ms_task as (
    select
        pt.payroll_event_id,
        pc.payroll_event_type,
        en.legal_entity_name,
        pc.payroll_legal_entity_id,
        pc.payroll_legal_entity_country_code,
        ac.country_active_contracts,
        case
            when ac.country_active_contracts > 600 then 'Mature'
            when ac.country_active_contracts >= 120 then 'Growing'
            else 'Not mature'
        end as country_maturity,
        pc.experience_type,
        pc.cycle_start_date,
        pc.cycle_end_date,
        pc.last_payroll_submitted_at,
        pc.expected_payroll_submission_date,
        pt.task_due_at,  -- NEW: bring in task due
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
        left join active_contracts as ac
            on
                pc.payroll_legal_entity_country_code = ac.payroll_legal_entity_country_code
                and date_trunc(month, pc.cycle_start_date) = ac.activity_month
                and pc.experience_type = ac.experience_type
    where
        pc.experience_type in ('GP')
        and pc.first_payroll_submitted_at is not null
        and pc.payroll_event_type = 'REGULAR'
        and pt.task_template_id in (10, 3000, 19, 29)
        and pc.cycle_start_date >= '2024-03-01'
        and pc.cycle_end_date < current_date()
),

events_format as (
    select distinct
        ae.payroll_event_id,
        mt.payroll_event_type,
        mt.legal_entity_name,
        mt.payroll_legal_entity_id,
        mt.payroll_legal_entity_country_code,
        mt.country_active_contracts,
        mt.country_maturity,
        mt.experience_type,
        mt.cycle_start_date,
        mt.cycle_end_date,
        mt.last_payroll_submitted_at,
        mt.expected_payroll_submission_date,
        null as task_due_at,  -- no due on amplitude event
        '0. Download Client Report' as task_name_ed,
        null as task_template_id,
        mt.payroll_current_version,
        ae.last_client_report_download_at as task_completed_at
    from amp_events as ae
        inner join ms_task as mt
            on
                ae.payroll_event_id = mt.payroll_event_id
                and ae.last_client_report_download_at between mt.cycle_start_date and mt.cycle_end_date
),

all_task_gp as (
    select * from events_format
    union all
    select * from ms_task
),

prev_task as (
    select
        *,
        lag(task_name_ed) over (partition by payroll_event_id order by task_name_ed) as previous_completed_task_name,
        lag(task_completed_at) over (partition by payroll_event_id order by task_name_ed) as previous_completed_task_at
    from all_task_gp
),

-- normalize and derive GP weekend flag
gp_enriched as (
    select
        *,
        cast(task_completed_at as timestamp_ntz) as completed_ntz,
        cast(previous_completed_task_at as timestamp_ntz) as prev_completed_ntz,
        cast(last_payroll_submitted_at as timestamp_ntz) as last_submitted_ntz,
        cast(expected_payroll_submission_date as timestamp_ntz) as expected_submit_ntz,
        cast(task_due_at as timestamp_ntz) as due_ntz,
        /* GP start point mirrors original logic */
        case
            when task_name_ed = '0. Download Client Report' then cast(last_payroll_submitted_at as timestamp_ntz)
            when task_name_ed = '1. Generate Deel G2N' then cast(coalesce(previous_completed_task_at, last_payroll_submitted_at) as timestamp_ntz)
            else cast(previous_completed_task_at as timestamp_ntz)
        end as start_ntz,
        -- In gp_enriched (and mirror in eor_enriched):
        /* BUSINESS MINUTES at start */
        (
            datediff('week', to_date('1970-01-05'), date_trunc('week', start_ntz)) * 5 * 1440
            + case
                when iff(date_part('dow', start_ntz) = 0, 7, date_part('dow', start_ntz)) between 1 and 5
                    then (
                        (iff(date_part('dow', start_ntz) = 0, 7, date_part('dow', start_ntz)) - 1) * 1440
                        + datediff('minute', date_trunc('day', start_ntz), start_ntz)
                    )
                else 5 * 1440
            end
        ) as bm_start_minutes,

        /* BUSINESS MINUTES at end */
        (
            datediff('week', to_date('1970-01-05'), date_trunc('week', completed_ntz)) * 5 * 1440
            + case
                when iff(date_part('dow', completed_ntz) = 0, 7, date_part('dow', completed_ntz)) between 1 and 5
                    then (
                        (iff(date_part('dow', completed_ntz) = 0, 7, date_part('dow', completed_ntz)) - 1) * 1440
                        + datediff('minute', date_trunc('day', completed_ntz), completed_ntz)
                    )
                else 5 * 1440
            end
        ) as bm_end_minutes,
        coalesce(
            date_part('dow', start_ntz) in (0, 6)
            or date_part('dow', completed_ntz) in (0, 6), false
        ) as boundary_is_weekend,
        coalesce(due_ntz is not null and date_part('dow', due_ntz) in (0, 6), false) as due_is_weekend
    from prev_task
),

gp_final as (
    select
        payroll_event_id,
        payroll_event_type,
        legal_entity_name,
        payroll_legal_entity_id,
        payroll_legal_entity_country_code,
        country_active_contracts,
        country_maturity,
        experience_type,
        cycle_start_date,
        cycle_end_date,
        last_payroll_submitted_at,
        expected_payroll_submission_date,
        task_due_at,
        task_name_ed,
        task_template_id,
        payroll_current_version,
        task_completed_at,
        previous_completed_task_name,
        previous_completed_task_at,
        due_is_weekend,
        {{ dbt_utils.generate_surrogate_key(['payroll_event_id','task_template_id']) }} as unique_key,

        -- raw elapsed
        datediff('hour', start_ntz, completed_ntz) as time_to_complete_hours,
        datediff('day', start_ntz, completed_ntz) as time_to_complete_days,
        case
            when due_is_weekend then datediff('minute', start_ntz, completed_ntz) / 60.0
            else greatest(0.0, (bm_end_minutes - bm_start_minutes) / 60.0)
        end as time_to_complete_weekday_hours,

        -- days (exclude weekends unless due_is_weekend)
        case
            when due_is_weekend then datediff('minute', start_ntz, completed_ntz) / 1440.0
            else greatest(0.0, (bm_end_minutes - bm_start_minutes) / 1440.0)
        end as time_to_complete_weekdays,
        -- "Justified" weekday metrics: if start or end occurs on a weekend,
        -- use RAW elapsed; otherwise use business-minutes (weekends excluded).
        case
            when (boundary_is_weekend or due_is_weekend) then datediff('minute', start_ntz, completed_ntz) / 60.0
            else greatest(0.0, (bm_end_minutes - bm_start_minutes) / 60.0)
        end as time_to_complete_weekday_hours_justified,
        case
            when (boundary_is_weekend or due_is_weekend) then datediff('minute', start_ntz, completed_ntz) / 1440.0
            else greatest(0.0, (bm_end_minutes - bm_start_minutes) / 1440.0)
        end as time_to_complete_weekdays_justified
    from gp_enriched
),

/* -------------------- EOR (unchanged from your last version, but explicit select) -------------------- */
eor_ms_task as (
    select
        pt.payroll_event_id,
        pc.payroll_event_type,
        en.legal_entity_name,
        pc.payroll_legal_entity_id,
        pc.payroll_legal_entity_country_code,
        ac.country_active_contracts,
        case
            when ac.country_active_contracts > 600 then 'Mature'
            when ac.country_active_contracts >= 120 then 'Growing'
            else 'Not mature'
        end as country_maturity,
        pc.experience_type,
        pc.cycle_start_date,
        pc.cycle_end_date,
        pc.last_payroll_submitted_at,
        pc.expected_payroll_submission_date,
        pt.task_due_at,
        case
            when pt.task_name = 'Payroll Report' then '0. Download Client Report'
            when pt.task_name = 'Generate Deel G2N' then '1. Generate Deel G2N'
            when pt.task_name in ('Upload Payslips', 'Upload payslips') then '2. Upload Payslips'
            when pt.task_name = 'Generate Net Salary Payout Package' then '3. Generate Net Salary Payout Package'
        end as task_name_ed,
        pt.task_template_id,
        pc.payroll_current_version,
        pt.task_completed_at
    from {{ ref('fact_pcc_tasks') }} as pt
        left join {{ ref('fact_payroll_cycles') }} as pc
            on pt.payroll_event_id = pc.payroll_event_id
        left join {{ ref('dim_legal_entity') }} as en
            on pc.payroll_legal_entity_id = en.legal_entity_id
        left join active_contracts as ac
            on
                pc.payroll_legal_entity_country_code = ac.payroll_legal_entity_country_code
                and date_trunc(month, pc.cycle_start_date) = ac.activity_month
                and pc.experience_type = ac.experience_type
    where
        pc.experience_type in ('EOR')
        and pc.payroll_event_type = 'REGULAR'
        and pt.task_template_id in (308, 317, 319, 3000, 325)
        and pc.cycle_start_date >= '2024-05-01'
        and pc.cycle_end_date < current_date()
),

eor_prev_task as (
    select
        *,
        lag(task_name_ed) over (partition by payroll_event_id order by task_name_ed) as previous_completed_task_name,
        lag(task_completed_at) over (partition by payroll_event_id order by task_name_ed) as previous_completed_task_at
    from eor_ms_task
),

eor_enriched as (
    select
        *,
        cast(task_completed_at as timestamp_ntz) as completed_ntz,
        cast(expected_payroll_submission_date as timestamp_ntz) as expected_submit_ntz,
        cast(previous_completed_task_at as timestamp_ntz) as prev_completed_ntz,
        cast(task_due_at as timestamp_ntz) as due_ntz,
        case
            when task_name_ed = '0. Download Client Report' then cast(expected_payroll_submission_date as timestamp_ntz)
            else cast(previous_completed_task_at as timestamp_ntz)
        end as start_ntz,
        -- In gp_enriched (and mirror in eor_enriched):
        /* BUSINESS MINUTES at start */
        (
            datediff('week', to_date('1970-01-05'), date_trunc('week', start_ntz)) * 5 * 1440
            + case
                when iff(date_part('dow', start_ntz) = 0, 7, date_part('dow', start_ntz)) between 1 and 5
                    then (
                        (iff(date_part('dow', start_ntz) = 0, 7, date_part('dow', start_ntz)) - 1) * 1440
                        + datediff('minute', date_trunc('day', start_ntz), start_ntz)
                    )
                else 5 * 1440
            end
        ) as bm_start_minutes,

        /* BUSINESS MINUTES at end */
        (
            datediff('week', to_date('1970-01-05'), date_trunc('week', completed_ntz)) * 5 * 1440
            + case
                when iff(date_part('dow', completed_ntz) = 0, 7, date_part('dow', completed_ntz)) between 1 and 5
                    then (
                        (iff(date_part('dow', completed_ntz) = 0, 7, date_part('dow', completed_ntz)) - 1) * 1440
                        + datediff('minute', date_trunc('day', completed_ntz), completed_ntz)
                    )
                else 5 * 1440
            end
        ) as bm_end_minutes,
        coalesce(
            date_part('dow', start_ntz) in (0, 6)
            or date_part('dow', completed_ntz) in (0, 6), false
        ) as boundary_is_weekend,
        coalesce(due_ntz is not null and date_part('dow', due_ntz) in (0, 6), false) as due_is_weekend
    from eor_prev_task
),

eor_final as (
    select
        payroll_event_id,
        payroll_event_type,
        legal_entity_name,
        payroll_legal_entity_id,
        payroll_legal_entity_country_code,
        country_active_contracts,
        country_maturity,
        experience_type,
        cycle_start_date,
        cycle_end_date,
        last_payroll_submitted_at,
        expected_payroll_submission_date,
        task_due_at,
        task_name_ed,
        task_template_id,
        payroll_current_version,
        task_completed_at,
        previous_completed_task_name,
        previous_completed_task_at,
        due_is_weekend,
        {{ dbt_utils.generate_surrogate_key(['payroll_event_id','task_template_id']) }} as unique_key,

        datediff('hour', start_ntz, completed_ntz) as time_to_complete_hours,
        datediff('day', start_ntz, completed_ntz) as time_to_complete_days,
        case
            when due_is_weekend then datediff('minute', start_ntz, completed_ntz) / 60.0
            else greatest(0.0, (bm_end_minutes - bm_start_minutes) / 60.0)
        end as time_to_complete_weekday_hours,

        -- days (exclude weekends unless due_is_weekend)
        case
            when due_is_weekend then datediff('minute', start_ntz, completed_ntz) / 1440.0
            else greatest(0.0, (bm_end_minutes - bm_start_minutes) / 1440.0)
        end as time_to_complete_weekdays,
        -- "Justified" weekday metrics: if start or end occurs on a weekend,
        -- use RAW elapsed; otherwise use business-minutes (weekends excluded).
        case
            when (boundary_is_weekend or due_is_weekend) then datediff('minute', start_ntz, completed_ntz) / 60.0
            else greatest(0.0, (bm_end_minutes - bm_start_minutes) / 60.0)
        end as time_to_complete_weekday_hours_justified,

        case
            when (boundary_is_weekend or due_is_weekend) then datediff('minute', start_ntz, completed_ntz) / 1440.0
            else greatest(0.0, (bm_end_minutes - bm_start_minutes) / 1440.0)
        end as time_to_complete_weekdays_justified
    from eor_enriched
),

final as (
    select * from eor_final
    union all
    select * from gp_final
)

select * from final
