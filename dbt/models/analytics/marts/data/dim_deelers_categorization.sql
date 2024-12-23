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
        status,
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
        team_name,
        manager_preferred_name,
        manager_work_email,
        job_title,
        timezone,
        acquired_org,
        region,
        residence_country,
        start_date,
        is_on_pto_now,
        is_worker_active
    from {{ ref('dim_deel_employees_hris') }}
    where is_last_record
    qualify row_number() over (partition by worker_id order by is_last_record) = 1 --exclude hybrids
)

select * from final
