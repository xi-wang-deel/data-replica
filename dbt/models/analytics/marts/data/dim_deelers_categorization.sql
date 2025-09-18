-- dim_deelers_categorization.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'data_internal',
        tags = ['daily']
    )
}}


with final as (
    select distinct
        hris_profile_id,
        hris_employment_id,
        worker_id,
        slack_user_id,
        manager_hris_profile_id,
        manager_worker_id,
        preferred_first_name,
        preferred_last_name,
        preferred_name,
        work_email,
        case when status = 'terminated' then 'inactive' else status end as status,
        department_top_level,
        parent_department,
        department,
        finance_department,
        department_tier_2,
        department_tier_3,
        department_tier_4,
        department_tier_5,
        department_tier_6,
        department_route,
        case
            when department_top_level != 'COGS' then null -- ops department only relevant for COGS
            when department_tier_3 = 'Customer Support & Services' or department_tier_2 = 'Customer Support & Services' -- CSS got renamed to CE but we want to backfill this on the ops side
                then 'Customer Experience'
            when department_tier_3 in ('FinTech Operations', 'FinTech')
                then 'FinTech' -- this used to be split into Payment Ops/FinTech Support but have been combined into one
            when department_tier_2 in ('Customer Operations', 'Operations')
                then nullif(department_tier_3, '')
            when department_tier_2 in ('Safeguard Global', 'Safeguard Pay')
                then 'Payroll Operations'
            else nullif(department_tier_2, '')
        end as ops_department, -- replicated logic from fact_workers_daily_activity, we should move this upstream if possible

        team_name,
        manager_preferred_name,
        manager_work_email,
        manager_slack_user_id,
        manager_route,
        manager_email_route,
        job_title,
        timezone,
        acquired_org,
        region,
        residence_country,
        case
            when tenure_months < 3 then 'New (<3 months)'
            when tenure_months between 3 and 11 then 'Early tenure (3-11 months)'
            when tenure_months between 12 and 36 then 'Established (12-36 months)'
            else 'Veteran (>36 months)'
        end as tenure_category,
        coalesce(count_direct_reports, 0) as count_direct_reports,
        start_date,
        coalesce(termination_end_date, completion_date) as end_date,
        is_on_pto_now,
        is_worker_active,
        is_manager
    from {{ ref('dim_deel_employees_hris') }}
    where is_last_record
    qualify row_number() over (partition by worker_id order by is_last_record) = 1 --exclude hybrids
)

select * from final
