-- int_deel_time_tracking.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_time_tracking',
    tags = ['hourly']
  )
}}

with time_tracking_contracts as (
                                    select
                                        c.contract_oid,
                                        c.employee_contract_id,
                                        c.contract_type,
                                        c.contract_country,
                                        c.is_hourly,
                                        c.contract_hourly_rate,
                                        pc.name,
                                        pc.invited_client_email,
                                        pc.client_profile_id,
                                        pc.status as contract_status,
                                        pc.contract_id,
                                        pc.admin_dash_link,
                                        pc.invited_contractor_email,
                                        sow.work_hours_per_week
                                    from
                                        {{ ref('stg_deel_time_tracking__contracts') }} as c
                                        left join {{ ref('stg_deel_public__contract') }} as pc
                                            on c.contract_oid = pc.contract_oid
                                        left join {{ ref('stg_deel_public__eor_contracts') }} as eorc
                                            on  eorc.contract_id = pc.contract_id
                                        left join {{ ref('stg_deel_public_eor__eor_sow') }} as sow
                                            on eorc.eor_contract_id = sow.eor_contract_id
                                        where sow.status='active'
)
, shifts as (
                select
                    s.shift_id,
                     s.time_sheet_id,
                     s.time_sheet_status,
                     s.shift_approval_due_date,
                     s.shift_start_at,
                     s.shift_end_at,
                     s.shift_description,
                     s.shift_type,
                     s.shift_total_hours,
                     s.shift_total_break,
                     s.shift_worked_hours,
                     ts.contract_oid
                from
                    {{ ref('stg_deel_time_tracking__shifts') }} as s
                    left join {{ ref('stg_deel_time_tracking__time_sheets') }} as ts
                        on s.time_sheet_id = ts.time_sheet_internal_id
)
, payroll_events as (
                        select
                            pe.contract_oid,
                             pe.payroll_event_id,
                             pe.created_at as payroll_event_created_at,
                             pe.cycle_start_date,
                             pe.cycle_end_date,
                             pe.cycle_lock_at,
                             datediff(day, pe.cycle_start_date, pe.cycle_end_date) as days_in_cycle,
                             {{ datediff_hours_excluding_weekends('pe.cycle_start_date', 'pe.cycle_end_date') }}/24 as weekdays_in_cycle,
                             dateadd(day,1,cycle_end_date) as submission_cut_off_date
                        from
                            {{ ref('int_deel_employment_payroll_events_joined') }} as pe
)
, final as (
                select
                    --IDS
                     ttc.contract_oid,
                     ttc.employee_contract_id,
                     ttc.client_profile_id,
                     ttc.contract_id,
                     s.shift_id,
                     s.time_sheet_id,
                     pe.payroll_event_id,
                    --STRINGS
                     ttc.contract_type,
                     ttc.contract_country,
                     ttc.name,
                     ttc.invited_client_email,
                     ttc.contract_status,
                     ttc.admin_dash_link,
                     ttc.invited_contractor_email,
                     s.shift_description,
                     s.shift_type,
                     s.time_sheet_status,
                    --NUMERIC
                     ttc.contract_hourly_rate,
                     ttc.work_hours_per_week,
                     s.shift_total_hours,
                     s.shift_total_break,
                     s.shift_worked_hours,
                     rank() over (partition by ttc.contract_oid order by pe.cycle_start_date) as cycle_rank,
                     pe.days_in_cycle,
                     pe.weekdays_in_cycle,
                    --BOOLEAN
                     ttc.is_hourly,
                    --DATES
                     s.shift_approval_due_date,
                     pe.cycle_start_date,
                     pe.cycle_end_date,
                     pe.submission_cut_off_date,
                    -- TIMESTAMPS
                     s.shift_start_at,
                     s.shift_end_at,
                     pe.payroll_event_created_at,
                     pe.cycle_lock_at
                from time_tracking_contracts ttc
                    left join shifts s
                on ttc.contract_oid = s.contract_oid
                    left join payroll_events pe
                on ttc.contract_oid = pe.contract_oid
                    where s.shift_start_at::date >= pe.cycle_start_date
                    and s.shift_end_at::date <= pe.cycle_end_date
)

select *
from final


