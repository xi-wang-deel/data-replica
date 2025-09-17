-- im_time_off
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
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
        termination_end_date,
        is_manager
    from {{ ref('dim_deel_employees_hris_cleaned') }}
),

dim_time_off_requests_source as (
    select *
    from {{ source('ddd_time_off', 'dim_time_off_requests_source') }}
    where organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
),

approvals as (
    select
        s.time_off_approval_id,
        s.time_off_id,
        s.reviewer_deel_people_id,
        s.approval_status,
        s.updated_at,
        max_by(s.time_off_approval_id, s.updated_at) over (partition by s.time_off_id) as last_approval_id,
        max(s.updated_at) over (partition by s.time_off_id) as last_updated_at,
        s.time_off_approval_id = last_approval_id as is_last_approval
    from {{ source('ddd_time_off', 'fact_time_off_approvals_source') }} as s
),

last_and_future_ptos as (
    select
        deel_people_id,
        max(case
            when status = 'USED' and end_date <= current_date then end_date
            when status = 'USED' and end_date > current_date then current_date
        end) as last_pto,
        coalesce(max(case when status = 'APPROVED' then start_date end) > current_date, false) as has_future_pto,
        datediff(day, last_pto, current_date) as days_since_last_pto,
        coalesce(days_since_last_pto = 0, false) as is_on_pto
    from dim_time_off_requests_source
    group by deel_people_id
),

time_off_requests as (
    select
        s.deel_people_id,
        s.time_off_id,
        case
            when s.status = 'USED' and current_date between s.start_date and s.end_date then 'ONGOING'
            else s.status
        end as pto_status,
        s.time_off_type,
        trim(lower(split_part(s.time_off_type, '-', 1))) as cleaned_type,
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
            else s.time_off_type
        end as time_off_category,
        s.amount,
        coalesce(date_trunc(week, current_date) between date_trunc(week, s.start_date) and date_trunc(week, s.end_date), false)
            as is_pto_request_this_week,
        coalesce(date_trunc(month, current_date) between date_trunc(month, s.start_date) and date_trunc(month, s.end_date), false)
            as is_pto_request_this_month,
        coalesce(date_trunc(quarter, current_date) between date_trunc(quarter, s.start_date) and date_trunc(quarter, s.end_date), false)
            as is_pto_request_this_quarter,
        coalesce(date_trunc(year, current_date) between date_trunc(year, s.start_date) and date_trunc(year, s.end_date), false)
            as is_pto_request_this_year,
        lfp.has_future_pto,
        lfp.days_since_last_pto,
        lfp.is_on_pto,
        s.start_date as pto_start_date,
        s.end_date as pto_end_date,
        s.requested_at
    from dim_time_off_requests_source as s
        left join last_and_future_ptos as lfp
            on s.deel_people_id = lfp.deel_people_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['r.time_off_id', 'a.time_off_approval_id']) }} as unique_key,
        r.time_off_id,
        a.time_off_approval_id,
        di_rec.worker_id as recipient_worker_id,
        di_rev.worker_id as reviewer_worker_id,
        di_rec.preferred_name,
        di_rec.manager_preferred_name,
        di_rec.department_top_level,
        di_rec.department,
        di_rec.finance_department,
        di_rec.contract_type_main,
        di_rec.worker_status,
        di_rec.worker_start_date,
        di_rec.termination_end_date,
        di_rev.preferred_name as reviewer_preferred_name,
        r.pto_status,
        r.time_off_type,
        r.time_off_category,
        a.approval_status,
        r.amount,
        r.is_pto_request_this_week,
        r.is_pto_request_this_month,
        r.is_pto_request_this_quarter,
        r.is_pto_request_this_year,
        r.has_future_pto,
        r.days_since_last_pto,
        r.is_on_pto,
        di_rev.is_manager as is_reviewer_manager,
        a.is_last_approval,
        r.pto_start_date,
        r.pto_end_date,
        r.requested_at,
        a.updated_at,
        a.last_updated_at
    from time_off_requests as r
        left join approvals as a
            on r.time_off_id = a.time_off_id
        left join deelers_info as di_rec
            on r.deel_people_id = di_rec.deel_people_id
        left join deelers_info as di_rev
            on a.reviewer_deel_people_id = di_rev.deel_people_id
)

select * from final
