-- change_requests

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    enabled = false
    )
}}

with base_data as (
    select
        coalesce(employee_id, '0') as worker_id,
        name as worker_name,
        req_no_ as request_number,
        submit_date_utc_ as submitted_date,
        date_trunc('MONTH', submit_date_utc_) as submitted_month,
        case
            when effective_date is null or effective_date = '' then null
            else try_to_date(effective_date)
        end as effective_date
    from {{ ref('stg_employees__hris_profiles_change_requests') }}
    where employee_id is not null or name is not null
),

-- Department changes
dept_changes as (
    select
        bd.worker_id,
        bd.worker_name,
        bd.request_number,
        'Org Structure' as category,
        'Department' as field_name,
        src.old_department as old_value,
        src.new_department as new_value,
        bd.submitted_date,
        bd.submitted_month,
        bd.effective_date
    from base_data as bd
        inner join {{ ref('stg_employees__hris_profiles_change_requests') }} as src
            on bd.worker_id = src.employee_id and bd.request_number = src.req_no_
    where
        src.old_department is distinct from src.new_department
        and (src.old_department is not null or src.new_department is not null)
),

-- Job title changes
title_changes as (
    select
        bd.worker_id,
        bd.worker_name,
        bd.request_number,
        'Employment' as category,
        'Job Title' as field_name,
        src.current_job_title as old_value,
        src.new_job_title as new_value,
        bd.submitted_date,
        bd.submitted_month,
        bd.effective_date
    from base_data as bd
        inner join {{ ref('stg_employees__hris_profiles_change_requests') }} as src
            on bd.worker_id = src.employee_id and bd.request_number = src.req_no_
    where
        src.current_job_title is distinct from src.new_job_title
        and (src.current_job_title is not null or src.new_job_title is not null)
),

-- Base compensation changes with cleaned values
base_comp_changes as (
    select
        bd.worker_id,
        bd.worker_name,
        bd.request_number,
        'Compensation' as category,
        'Base Compensation' as field_name,
        -- Clean old value
        case
            when regexp_like(src.old_base_compensation, 'unknown|-') then null
            when regexp_replace(src.old_base_compensation, '[^0-9,\\.]', '') in ('', '.') then null
            else to_number(regexp_replace(regexp_replace(src.old_base_compensation, '[^0-9,\\.]', ''), ',', ''))::string
        end as old_value,
        -- Clean new value
        case
            when regexp_replace(src.new_base_compensation, '[^0-9,\\.]', '') in ('', '.') then null
            else to_number(regexp_replace(regexp_replace(src.new_base_compensation, '[^0-9,\\.]', ''), ',', ''))::string
        end as new_value,
        bd.submitted_date,
        bd.submitted_month,
        bd.effective_date
    from base_data as bd
        inner join {{ ref('stg_employees__hris_profiles_change_requests') }} as src
            on bd.worker_id = src.employee_id and bd.request_number = src.req_no_
    where
        src.old_base_compensation is distinct from src.new_base_compensation
        and (src.old_base_compensation is not null or src.new_base_compensation is not null)
),

var_comp_changes as (
    select
        bd.worker_id,
        bd.worker_name,
        bd.request_number,
        'Compensation' as category,
        'Variable Compensation' as field_name,
        -- Clean old value
        case
            when regexp_replace(src.old_variable_compensation, '[^0-9,\\.]', '') in ('', '.') then null
            else to_number(regexp_replace(regexp_replace(src.old_variable_compensation, '[^0-9,\\.]', ''), ',', ''))::string
        end as old_value,
        -- Clean new value
        case
            when regexp_replace(src.new_variable_compensation, '[^0-9,\\.]', '') in ('', '.') then null
            else to_number(regexp_replace(regexp_replace(src.new_variable_compensation, '[^0-9,\\.]', ''), ',', ''))::string
        end as new_value,
        bd.submitted_date,
        bd.submitted_month,
        bd.effective_date
    from base_data as bd
        inner join {{ ref('stg_employees__hris_profiles_change_requests') }} as src
            on bd.worker_id = src.employee_id and bd.request_number = src.req_no_
    where
        src.old_variable_compensation is distinct from src.new_variable_compensation
        and (src.old_variable_compensation is not null or src.new_variable_compensation is not null)
),

-- Manager changes
manager_changes as (
    select
        bd.worker_id,
        bd.worker_name,
        bd.request_number,
        'Org Structure' as category,
        'Manager' as field_name,
        'Previous Manager' as old_value,
        src.new_manager as new_value,
        bd.submitted_date,
        bd.submitted_month,
        bd.effective_date
    from base_data as bd
        inner join {{ ref('stg_employees__hris_profiles_change_requests') }} as src
            on bd.worker_id = src.employee_id and bd.request_number = src.req_no_
    where
        src.new_manager is not null
        and src.will_this_result_in_a_change_to_direct_manager_ = 'TRUE'
),

-- Region changes
region_changes as (
    select
        bd.worker_id,
        bd.worker_name,
        bd.request_number,
        'Location' as category,
        'Region' as field_name,
        'Previous Region' as old_value,
        src.new_region as new_value,
        bd.submitted_date,
        bd.submitted_month,
        bd.effective_date
    from base_data as bd
        inner join {{ ref('stg_employees__hris_profiles_change_requests') }} as src
            on bd.worker_id = src.employee_id and bd.request_number = src.req_no_
    where src.new_region is not null
),

-- Team changes
team_changes as (
    select
        bd.worker_id,
        bd.worker_name,
        bd.request_number,
        'Org Structure' as category,
        'Team' as field_name,
        'Previous Team' as old_value,
        src.new_team as new_value,
        bd.submitted_date,
        bd.submitted_month,
        bd.effective_date
    from base_data as bd
        inner join {{ ref('stg_employees__hris_profiles_change_requests') }} as src
            on bd.worker_id = src.employee_id and bd.request_number = src.req_no_
    where src.new_team is not null
),

-- Combine all change types
joined_tables as (
    select * from dept_changes
    union all
    select * from title_changes
    union all
    select * from base_comp_changes
    union all
    select * from var_comp_changes
    union all
    select * from manager_changes
    union all
    select * from region_changes
    union all
    select * from team_changes
    order by effective_date, worker_id, submitted_date, category, field_name
)

select jt.* from joined_tables as jt
    left join {{ ref('dim_deel_employees_hris_cleaned') }} as hc
        on jt.worker_id = hc.worker_id
where regexp_like(jt.worker_id, '^[0-9]+$')
