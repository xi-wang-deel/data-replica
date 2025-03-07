-- dim_deel_core
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}

with final as (
    select
        worker_id,
        deel_people_id,
        preferred_first_name,
        preferred_last_name,
        preferred_name,
        legal_first_name,
        legal_middle_name,
        legal_last_name,
        work_email,
        job_title,
        worker_start_date as start_date,
        coalesce(contract_country_code, residence_country_code) as country,
        region,
        department,
        case
            when department_top_level like '%R&D%' then 'R&D'
            when department_top_level like '%S&M%' or department_top_level like '%Sales%' then 'S&M'
            else department_top_level
        end as department_top_level,
        department_tier_2,
        department_tier_3,
        finance_department,
        termination_end_date as end_date,
        termination_impact,
        termination_type,
        case
            when termination_type = 'Voluntary' and termination_impact = 'Regrettable' then 'Voluntary Regrettable'
            when termination_type = 'Voluntary' and termination_impact = 'Non-regrettable' then 'Voluntary Non-Regrettable'
            when termination_type = 'Involuntary' and termination_impact = 'Regrettable' then 'Involuntary Regrettable'
            when termination_type = 'Involuntary' and termination_impact = 'Non-regrettable' then 'Involuntary Non-Regrettable' -- Catches any unexpected combinations
        end as termination_category,
        termination_reason,
        case
            when start_date > current_date then 'Future Start'
            when
                start_date <= current_date
                and (
                    (termination_end_date is null)
                    or termination_end_date > current_date()
                ) then 'Active'
            when start_date = termination_end_date then 'Never Started'
            else 'Terminated'
        end as worker_status,
        department_head,
        manager_preferred_name,
        manager_level_2,
        manager_level_3,

        -- Add calculated fields for analytics
        greatest(datediff(day, start_date, coalesce(termination_end_date, current_date)), 0) as tenure_days,
        greatest(datediff(month, start_date, coalesce(termination_end_date, current_date)), 0) as tenure_months,
        current_timestamp as table_updated_at

    from {{ ref('dim_deel_employees_hris_cleaned') }}

    where
        start_date is not null
        and department_top_level is not null
)

select * from final
