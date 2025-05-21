-- im_termination_requests_clean

{{
  config(
    materialized = 'table', 
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    )
}}

with src as (
    select
        t.* exclude (eid, deel_email_address, personal_email),
        coalesce(hc.worker_id::text, t.eid::text) as eid,
        coalesce(hc.work_email, t.deel_email_address) as deel_email_address,
        coalesce(hc.personal_email, t.personal_email) as personal_email
    from {{ ref('stg_employees__termination_tracker') }} as t
        left join {{ ref('dim_deel_employees_hris_cleaned') }} as hc
            on
                t.eid::text = hc.worker_id::text
                or trim(lower(t.team_member_full_name)) = trim(lower(hc.preferred_name))
                or trim(lower(t.personal_email)) = trim(lower(hc.personal_email))
                or trim(lower(t.deel_email_address)) = trim(lower(hc.work_email))

),

prep as (
    select
        nullif(trim(eid), '') as worker_id,
        nullif(trim(team_member_full_name), '') as worker_name,
        nullif(trim(deel_email_address), '') as deel_work_email,
        nullif(trim(personal_email_deel_), '') as personal_email_in_hris,
        nullif(trim(personal_email), '') as personal_email_latest,
        nullif(trim(assignee), '') as jira_assignee,
        nullif(trim(manager_text_), '') as manager_name,
        nullif(trim(hrbp), '') as hrbp,

        case
            when upper(trim(eligible_for_rehire)) = 'YES' then true
            when upper(trim(eligible_for_rehire)) = 'NO' then false
        end as is_eligible_for_rehire,

        case
            when upper(trim(is_a_people_manager)) = 'YES' then true
            when upper(trim(is_a_people_manager)) = 'NO' then false
        end as is_people_manager,

        case
            when regrettable_non_regrettable ilike 'Regrettable' then true
            when regrettable_non_regrettable ilike 'Non-Regrettable' then false
        end as is_regrettable,

        nullif(trim(termination_type), '') as termination_type_raw,

        case
            when termination_type ilike '%involuntary%' then 'Involuntary'
            when termination_type ilike '%voluntary%' then 'Voluntary'
        end as voluntary_or_involuntary,

        case
            when termination_type ilike '%FTE%' then 'FTE'
            when termination_type ilike '%IC%' then 'IC'
        end as worker_type,

        nullif(trim(status), '') as access_completion_status,
        nullif(trim(issue_type), '') as jira_issue_type,
        nullif(trim(priority), '') as jira_priority,

        try_to_timestamp_ntz(created) as created_ts_utc,
        try_to_timestamp_ntz(updated) as updated_ts_utc,
        try_to_timestamp_ntz(finalised_end_date_time) as finalised_end_ts_utc,
        try_to_date(termination_date_people_) as termination_date_people,

        nullif(trim(current_department), '') as current_department_path,
        nullif(trim(department_people_), '') as department_path_people,
        nullif(trim(employee_location), '') as employee_location,
        nullif(trim(acquired_company_hire), '') as acquired_company,

        nullif(trim(termination_reason), '') as termination_reason_text,
        nullif(trim(termination_reason_code_vol_), '') as termination_reason_code_vol,
        nullif(trim(termination_reason_code_invol_), '') as termination_reason_code_invol,

        nullif(trim(summary), '') as jira_summary
    from src
    where not (
        trim(eid) is null
        and (termination_type ilike '%#N/A%' or trim(termination_type) = '')
    )
),

enriched as (
    select
        p.*,

        coalesce(
            nullif(p.termination_reason_code_vol, ''),
            nullif(p.termination_reason_code_invol, ''),
            p.termination_reason_text
        ) as termination_reason_raw,

        coalesce(
            p.termination_date_people,
            p.finalised_end_ts_utc::date
        ) as termination_effective_date,

        coalesce(termination_effective_date > current_date(), false) as is_future_termination,

        datediff(
            'day',
            current_date(),
            termination_effective_date
        ) as days_until_termination

    from prep as p
)

select
    {{ dbt_utils.generate_surrogate_key (['worker_id', 'created_ts_utc']) }} as unique_key,
    worker_id,
    worker_name,
    deel_work_email,
    personal_email_latest,

    manager_name,
    hrbp,
    is_people_manager,
    is_eligible_for_rehire,
    is_regrettable,
    worker_type,
    voluntary_or_involuntary,

    termination_type_raw as termination_type,
    termination_reason_raw,

    created_ts_utc,
    updated_ts_utc,
    finalised_end_ts_utc,
    termination_date_people,
    termination_effective_date,
    is_future_termination,
    days_until_termination,

    department_path_people,
    employee_location,
    acquired_company,

    termination_reason_code_vol,
    termination_reason_code_invol
from enriched

where worker_name != 'test'
