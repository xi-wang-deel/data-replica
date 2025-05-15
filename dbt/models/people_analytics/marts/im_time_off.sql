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
        time_off_approval_id = last_approval_id as is_last_approval,
        reviewer_worker_id,
        reviewer_preferred_name,
        updated_at,
        is_reviewer_manager
    from {{ ref('deel_fact_time_off_approvals') }}
),

time_off_categories as (
    select distinct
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
        end as category
    from {{ ref('deel_time_off_requests') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key (['r.time_off_id', 'a.time_off_approval_id']) }} as unique_key,
        r.time_off_id,
        a.time_off_approval_id,
        r.requestor_worker_id,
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
        r.time_off_type,
        c.category as time_off_category,

        r.tracking_cadence,
        case
            when r.pto_status = 'USED' and current_date between r.pto_start_date and r.pto_end_date then 'ONGOING'
            else r.pto_status
        end as pto_status,
        a.approval_status,

        r.amount,

        r.is_pto_request_this_week,
        r.is_pto_request_this_month,
        r.is_pto_request_this_quarter,
        r.is_pto_request_this_year,
        r.has_future_pto,
        r.days_since_last_pto,
        r.is_on_pto,
        r.is_self_requested,
        a.is_reviewer_manager,
        a.reviewer_worker_id = r.recipient_worker_id as is_recipient_reviewer,
        a.is_last_approval,
        r.pto_start_date,
        r.pto_end_date,
        r.requested_at,
        a.updated_at,
        r.last_approved_at

    from {{ ref('deel_time_off_requests') }} as r
        left join approvals as a
            on r.time_off_id = a.time_off_id
        left join time_off_categories as c
            on r.time_off_type = c.time_off_type
)

select *
from final
