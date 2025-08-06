-- im_time_off
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    )
}}

with approvals as (
    select
        time_off_id,
        time_off_approval_id,
        approval_status,
        max_by(time_off_approval_id, updated_at) over (partition by time_off_id) as last_approval_id,
        max(updated_at) over (partition by time_off_id) as last_updated_at,
        time_off_approval_id = last_approval_id as is_last_approval,
        reviewer_worker_id,
        reviewer_preferred_name,
        updated_at,
        is_reviewer_manager
    from {{ ref('deel_fact_time_off_approvals') }}
),

time_off_requests as (
    select
        time_off_id,
        recipient_worker_id,
        preferred_name,
        manager_preferred_name,
        department_top_level,
        department,
        finance_department,
        contract_type_main,
        worker_status,
        worker_start_date,
        termination_end_date,
        case
            when pto_status = 'USED' and current_date between pto_start_date and pto_end_date then 'ONGOING'
            else pto_status
        end as pto_status,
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
        end as time_off_category,
        amount,
        is_pto_request_this_week,
        is_pto_request_this_month,
        is_pto_request_this_quarter,
        is_pto_request_this_year,
        has_future_pto,
        days_since_last_pto,
        is_on_pto,
        pto_start_date,
        pto_end_date,
        requested_at
    from {{ ref('deel_time_off_requests') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key (['r.time_off_id', 'a.time_off_approval_id']) }} as unique_key,
        r.time_off_id,
        a.time_off_approval_id,
        r.recipient_worker_id,
        a.reviewer_worker_id,
        r.preferred_name,
        r.manager_preferred_name,
        r.department_top_level,
        r.department,
        r.finance_department,
        r.contract_type_main,
        r.worker_status,
        r.worker_start_date,
        r.termination_end_date,
        a.reviewer_preferred_name,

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
        a.is_reviewer_manager,
        a.is_last_approval,
        r.pto_start_date,
        r.pto_end_date,
        r.requested_at,
        a.updated_at,
        a.last_updated_at

    from time_off_requests as r
        left join approvals as a
            on r.time_off_id = a.time_off_id
)

select *
from final
