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
    from {{ ref('fact_payroll_processing') }}
    where
        experience_type in ('GP', 'EOR')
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
        -- we are only measuring efficiency of regular cycles at this time
        and pc.payroll_event_type = 'REGULAR'
        and pt.task_template_id in (10, 3000, 19, 29)
        -- this is the first full month that we launched PCC for GP
        and pc.cycle_start_date >= '2024-03-01'
        -- to filter our incomplete cycle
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
        lag(task_name_ed) over (
            partition by payroll_event_id
            order by task_name_ed
        ) as previous_completed_task_name,
        lag(task_completed_at) over (
            partition by payroll_event_id
            order by task_name_ed
        ) as previous_completed_task_at

    from all_task_gp
),

gp_final as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(['payroll_event_id','task_template_id']) }} as unique_key,
        case
            when task_name_ed = '0. Download Client Report' then datediff(hour, last_payroll_submitted_at, task_completed_at)
            when
                task_name_ed = '1. Generate Deel G2N'
                then datediff(hour, coalesce(previous_completed_task_at, last_payroll_submitted_at), task_completed_at)
            else
                datediff(hour, previous_completed_task_at, task_completed_at)
        end as time_to_complete_hours,
        case
            when task_name_ed = '0. Download Client Report'
                then
                    (
                        datediff(minute, last_payroll_submitted_at, task_completed_at) / 60.0
                        - 2 * floor(datediff(day, last_payroll_submitted_at, task_completed_at) / 7) * 24
                        - case when date_part('dow', task_completed_at) = 0 and date_part('dow', last_payroll_submitted_at) != 0 then 24 else 0 end
                        + case when date_part('dow', last_payroll_submitted_at) = 6 and date_part('dow', task_completed_at) != 6 then 24 else 0 end
                    )

            when task_name_ed = '1. Generate Deel G2N'
                then
                    (
                        datediff(minute, coalesce(previous_completed_task_at, last_payroll_submitted_at), task_completed_at) / 60.0
                        - 2 * floor(datediff(day, coalesce(previous_completed_task_at, last_payroll_submitted_at), task_completed_at) / 7) * 24
                        - case
                            when
                                date_part('dow', task_completed_at) = 0
                                and date_part('dow', coalesce(previous_completed_task_at, last_payroll_submitted_at)) != 0
                                then 24
                            else 0
                        end
                        + case
                            when
                                date_part('dow', coalesce(previous_completed_task_at, last_payroll_submitted_at)) = 6
                                and date_part('dow', task_completed_at) != 6
                                then 24
                            else 0
                        end
                    )

            else
                (
                    datediff(minute, previous_completed_task_at, task_completed_at) / 60.0
                    - 2 * floor(datediff(day, previous_completed_task_at, task_completed_at) / 7) * 24
                    - case when date_part('dow', task_completed_at) = 0 and date_part('dow', previous_completed_task_at) != 0 then 24 else 0 end
                    + case when date_part('dow', previous_completed_task_at) = 6 and date_part('dow', task_completed_at) != 6 then 24 else 0 end
                )
        end as time_to_complete_weekday_hours,
        case
            when task_name_ed = '0. Download Client Report' then datediff(day, last_payroll_submitted_at, task_completed_at)
            when
                task_name_ed = '1. Generate Deel G2N'
                then datediff(day, coalesce(previous_completed_task_at, last_payroll_submitted_at), task_completed_at)
            else
                datediff(day, previous_completed_task_at, task_completed_at)
        end as time_to_complete_days,
        case
            when task_name_ed = '0. Download Client Report'
                then
                    (
                        datediff(minute, last_payroll_submitted_at, task_completed_at) / 1440.0
                        - 2 * floor(datediff(day, last_payroll_submitted_at, task_completed_at) / 7)
                        - case when date_part('dow', task_completed_at) = 0 and date_part('dow', last_payroll_submitted_at) != 0 then 1 else 0 end
                        + case when date_part('dow', last_payroll_submitted_at) = 6 and date_part('dow', task_completed_at) != 6 then 1 else 0 end
                    )

            when task_name_ed = '1. Generate Deel G2N'
                then
                    (
                        datediff(minute, coalesce(previous_completed_task_at, last_payroll_submitted_at), task_completed_at) / 1440.0
                        - 2 * floor(datediff(day, coalesce(previous_completed_task_at, last_payroll_submitted_at), task_completed_at) / 7)
                        - case
                            when
                                date_part('dow', task_completed_at) = 0
                                and date_part('dow', coalesce(previous_completed_task_at, last_payroll_submitted_at)) != 0
                                then 1
                            else 0
                        end
                        + case
                            when
                                date_part('dow', coalesce(previous_completed_task_at, last_payroll_submitted_at)) = 6
                                and date_part('dow', task_completed_at) != 6
                                then 1
                            else 0
                        end
                    )

            else
                (
                    datediff(minute, previous_completed_task_at, task_completed_at) / 1440.0
                    - 2 * floor(datediff(day, previous_completed_task_at, task_completed_at) / 7)
                    - case when date_part('dow', task_completed_at) = 0 and date_part('dow', previous_completed_task_at) != 0 then 1 else 0 end
                    + case when date_part('dow', previous_completed_task_at) = 6 and date_part('dow', task_completed_at) != 6 then 1 else 0 end
                )
        end as time_to_complete_weekdays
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
        left join active_contracts as ac
            on
                pc.payroll_legal_entity_country_code = ac.payroll_legal_entity_country_code
                and date_trunc(month, pc.cycle_start_date) = ac.activity_month
                and pc.experience_type = ac.experience_type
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

        -- Raw time to complete (in hours)
        case
            when task_name_ed = '0. Payroll Report'
                then datediff(hour, expected_payroll_submission_date, task_completed_at)
            else datediff(hour, previous_completed_task_at, task_completed_at)
        end as time_to_complete_hours,

        -- Weekday-adjusted time to complete (in hours)
        case
            when task_name_ed = '0. Payroll Report'
                then (
                    datediff(minute, expected_payroll_submission_date, task_completed_at) / 60.0
                    - 2 * floor(datediff(day, expected_payroll_submission_date, task_completed_at) / 7) * 24
                    - case
                        when
                            date_part('dow', task_completed_at) = 0
                            and date_part('dow', expected_payroll_submission_date) != 0 then 24
                        else 0
                    end
                    + case
                        when
                            date_part('dow', expected_payroll_submission_date) = 6
                            and date_part('dow', task_completed_at) != 6 then 24
                        else 0
                    end
                )
            else (
                datediff(minute, previous_completed_task_at, task_completed_at) / 60.0
                - 2 * floor(datediff(day, previous_completed_task_at, task_completed_at) / 7) * 24
                - case
                    when
                        date_part('dow', task_completed_at) = 0
                        and date_part('dow', previous_completed_task_at) != 0 then 24
                    else 0
                end
                + case
                    when
                        date_part('dow', previous_completed_task_at) = 6
                        and date_part('dow', task_completed_at) != 6 then 24
                    else 0
                end
            )
        end as time_to_complete_weekday_hours,

        -- Raw time to complete (in days)
        case
            when task_name_ed = '0. Payroll Report'
                then datediff(day, expected_payroll_submission_date, task_completed_at)
            else datediff(day, previous_completed_task_at, task_completed_at)
        end as time_to_complete_days,

        -- Weekday-adjusted time to complete (in days)
        case
            when task_name_ed = '0. Payroll Report'
                then (
                    datediff(minute, expected_payroll_submission_date, task_completed_at) / 1440.0
                    - 2 * floor(datediff(day, expected_payroll_submission_date, task_completed_at) / 7)
                    - case
                        when
                            date_part('dow', task_completed_at) = 0
                            and date_part('dow', expected_payroll_submission_date) != 0 then 1
                        else 0
                    end
                    + case
                        when
                            date_part('dow', expected_payroll_submission_date) = 6
                            and date_part('dow', task_completed_at) != 6 then 1
                        else 0
                    end
                )
            else (
                datediff(minute, previous_completed_task_at, task_completed_at) / 1440.0
                - 2 * floor(datediff(day, previous_completed_task_at, task_completed_at) / 7)
                - case
                    when
                        date_part('dow', task_completed_at) = 0
                        and date_part('dow', previous_completed_task_at) != 0 then 1
                    else 0
                end
                + case
                    when
                        date_part('dow', previous_completed_task_at) = 6
                        and date_part('dow', task_completed_at) != 6 then 1
                    else 0
                end
            )
        end as time_to_complete_weekdays

    from eor_prev_task
    where 1 = 1
    -- and task_name_ed != '0. Payroll Report'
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
