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
        hris_profile_id,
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

time_off_profiles as (
    select
        time_off_profile_id,
        hris_profile_id
    from {{ ref('stg_deel_time_off__profiles') }}
),

time_offs as (
    select
        time_off_id,
        time_off_type_id,
        to_rec.hris_profile_id as recipient_profile_id,
        to_req.hris_profile_id as requester_profile_id,
        status,
        reason,
        amount,
        requested_at,
        start_date,
        end_date,
        max(case
            when status = 'USED' and end_date <= current_date then end_date
            when status = 'USED' and end_date > current_date then current_date
        end) as last_pto,
        coalesce(max(case when status = 'APPROVED' then start_date end) > current_date, false) as has_future_pto,
        datediff(day, last_pto, current_date) as days_since_last_pto,
        coalesce(days_since_last_pto = 0, false) as is_on_pto
    from {{ ref('stg_deel_time_off__time_offs') }} as t
        left join time_off_profiles as to_rec on t.recipient_profile_id = to_rec.time_off_profile_id
        left join time_off_profiles as to_req on t.recipient_profile_id = to_req.time_off_profile_id
    group by all
),

time_off_types as (
    select
        id as time_off_type_id,
        policy_id,
        time_off_type,
        trim(lower(split_part(time_off_type, '-', 1))) as cleaned_type,
        case
            when cleaned_type = 'vacation / personal (deel)' then 'Vacation/Personal'
            when cleaned_type = 'public holidays (deel)' then 'Holiday'
            when cleaned_type = 'vacation' then 'Vacation/Personal'
            when cleaned_type = 'public holidays' then 'Holiday'
            when cleaned_type = 'sick leave' then 'Sick Leave'
            when cleaned_type = 'unpaid leave' then 'Unpaid Leave'
            when cleaned_type = 'bereavement leave (deel)' then 'Bereavement Leave'
            when cleaned_type = 'bereavement leave' then 'Bereavement Leave'
            when cleaned_type = 'other leave' then 'Other'
            else time_off_type
        end as time_off_category
    from {{ ref('stg_deel_time_off__time_off_types') }}
),

policies as (
    select
        policy_id,
        organization_id,
        name as policy_name,
        tracking_cadence
    from {{ ref('stg_deel_time_off__policies') }}
),

final as (
    select
        s.time_off_id,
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
        t.time_off_type,
        t.time_off_category,
        p.policy_name,
        p.tracking_cadence,
        case
            when s.status = 'USED' and current_date between s.start_date and s.end_date then 'ONGOING'
            else s.status
        end as pto_status,
        s.reason,
        s.amount,
        s.days_since_last_pto,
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
        s.has_future_pto,
        s.is_on_pto,
        s.start_date as pto_start_date,
        s.end_date as pto_end_date,

        s.requested_at,
        requestor_worker_id = recipient_worker_id as is_self_requested
    from time_offs as s
        inner join time_off_types as t
            on s.time_off_type_id = t.time_off_type_id
        inner join policies as p
            on t.policy_id = p.policy_id
        left join deelers_info as di_rec
            on s.recipient_profile_id = di_rec.deel_people_id
        left join deelers_info as di_req
            on s.requester_profile_id = di_req.deel_people_id
    where p.organization_id = 3536
)

select *
from final
