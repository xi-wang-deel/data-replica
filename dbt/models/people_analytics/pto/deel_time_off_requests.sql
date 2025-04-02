-- deel_time_off_requests.sql 

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'deel_pto',
    tags = ['people'],
    )
}}

with deelers_info as (
    select
        deel_people_id,
        worker_id,
        preferred_name,
        manager_preferred_name,
        department_top_level,
        contract_type_main,
        department,
        finance_department,
        worker_status,
        worker_start_date,
        termination_end_date
    from {{ ref('dim_deel_employees_hris_cleaned') }}
),

last_and_future_ptos as (
    select
        recipient_deel_people_id,
        max(case
            when status = 'USED' and end_date <= current_date then end_date
            when status = 'USED' and end_date > current_date then current_date
        end) as last_pto,
        coalesce(max(case when status = 'APPROVED' then start_date end) > current_date, false) as has_future_pto,
        datediff(day, last_pto, current_date) as days_since_last_pto,
        coalesce(days_since_last_pto = 0, false) as is_on_pto

    from {{ ref('dim_time_off_requests_source') }}
    where organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
    group by all
),

final as (
    select
        s.time_off_id,
        s.policy_id,
        di_req.worker_id as requestor_worker_id,
        di_rec.worker_id as recipient_worker_id,
        di_rec.preferred_name,
        di_rec.manager_preferred_name,
        di_rec.department_top_level,
        di_rec.department,
        di_rec.finance_department,
        di_rec.contract_type_main,
        di_rec.worker_status,
        di_rec.worker_start_date,
        di_rec.termination_end_date,
        s.time_off_type,
        s.policy_name,

        s.entitlement_unit,
        s.balance_tracking_type,
        s.tracking_cadence,
        s.status as pto_status,
        s.reason,
        s.amount,
        lfp.days_since_last_pto,

        coalesce(date_trunc(week, current_date) between date_trunc(week, s.start_date) and date_trunc(week, s.end_date), false)
            as is_pto_request_this_week,
        coalesce(date_trunc(month, current_date) between date_trunc(month, s.start_date) and date_trunc(month, s.end_date), false)
            as is_pto_request_this_month,
        coalesce(
            date_trunc(quarter, current_date) between date_trunc(quarter, s.start_date) and date_trunc(quarter, s.end_date),
            false
        ) as is_pto_request_this_quarter,
        coalesce(date_trunc(year, current_date) between date_trunc(year, s.start_date) and date_trunc(year, s.end_date), false)
            as is_pto_request_this_year,
        lfp.has_future_pto,
        lfp.is_on_pto,
        requestor_worker_id = recipient_worker_id as is_self_requested,
        s.start_date as pto_start_date,
        s.end_date as pto_end_date,
        s.requested_at,
        s.last_approved_at

    from {{ ref('dim_time_off_requests_source') }} as s
        left join deelers_info as di_req
            on s.requestor_deel_people_id = di_req.deel_people_id
        left join deelers_info as di_rec
            on s.recipient_deel_people_id = di_rec.deel_people_id
        left join last_and_future_ptos as lfp
            on s.recipient_deel_people_id = lfp.recipient_deel_people_id
    where s.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
)

select *
from final
