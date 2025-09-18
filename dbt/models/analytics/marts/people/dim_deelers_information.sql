-- dim_deelers_information.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'data_internal',
        tags = ['daily']
    )
}}


with final as (
    select
        -- IDs
        hris_employment_id,
        legal_entity_id,
        contract_id as contract_oid,
        external_id,
        deel_people_id,
        slack_user_id,
        worker_id,
        hris_profile_id,
        group_id,

        -- CONTRACT & EMPLOYMENT DETAILS
        contract_status,
        contract_type,
        worker_start_date,
        contract_start_date,
        worker_status,
        type,
        legal_entity_name,

        -- WORKER PERSONAL & CONTACT INFORMATION
        preferred_first_name,
        preferred_last_name,
        preferred_name,
        work_email,

        -- TENURE INFORMATION
        tenure_days,
        tenure_months,
        tenure_years,
        tenure_tier,
        case
            when tenure_months < 3 then 'New (<3 months)'
            when tenure_months between 3 and 11 then 'Early tenure (3-11 months)'
            when tenure_months between 12 and 36 then 'Established (12-36 months)'
            else 'Veteran (>36 months)'
        end as tenure_category,

        -- ROLE & JOB INFORMATION
        job_title,
        seniority_level,
        job_profile,
        job_level,
        job_level_description,
        job_level_number,
        eeo_category,
        days_in_current_role,
        months_in_current_role,
        years_in_current_role,
        time_in_role_bucket,

        -- ORGANIZATIONAL HIERARCHY & REPORTING
        group_name,
        count_direct_reports,
        manager_preferred_name,
        manager_first_name,
        manager_last_name,
        manager_work_email,
        manager_worker_id,
        manager_level_2,
        manager_level_3,
        manager_level_4,
        manager_level_5,
        manager_level_6,
        manager_level_7,
        manager_level_8,
        manager_level_9,
        manager_level_10,
        manager_route,
        manager_email_route,
        is_manager,
        has_manager_role,

        -- DEPARTMENT & BUSINESS UNIT INFORMATION
        parent_department,
        department_top_level,
        division,
        department,
        finance_department,
        department_route,
        department_tier_2,
        department_tier_3,
        department_tier_4,
        department_tier_5,
        business_control,
        hc_planning_group,
        acquired_org,

        -- HR & SUPPORT
        hr_business_partner,
        hrbp_email,
        department_head,

        -- GEOGRAPHICAL & SALES RELATED
        timezone,
        region,
        residence_country,
        residence_country_code,
        sales_product_line,
        sales_region,
        sales_segment,
        sales_subregion,
        -- sales_team,

        -- DEMOGRAPHICS / OTHER
        generation_bucket

    from {{ ref('dim_deel_employees_hris_cleaned') }}
)

select * from final
