-- fact_ashby_ops_openings.sql

{{
  config(
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'shared',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Identifiers & Keys
        opening_id,
        job_id,
        team_id,
        identifier,
        worker_id,

        -- Core Opening Details
        description,
        opening_state,
        close_reason_text,
        priority,
        time_to_fill,
        is_backfill,

        -- Team & Org Structure
        team_name,
        team_route,
        team_top_level,
        hc_planning_group,

        -- Job Classification & Standardization
        employment_type,
        employment_type_fte_ic,
        hc_type,
        prm_pim_family,

        -- Sales-Specific Dimensions
        sales_lead,

        -- Headcount & Approval Tracking
        target_hire_date,
        target_hire_month,
        custom_field_target_hire_date,

        -- Finance & Department Info
        finance_department,
        country_tier,
        prm_pim_country,

        -- People & Roles
        hired_worker,
        hired_worker_email,
        department_head,
        director,
        manager_preferred_name,
        manager_worker_id,


        -- Compensation
        compensation_range,

        -- Audit & Change Tracking
        change_date,

        -- Backfill
        backfill_name

    from {{ ref('int_ashby_openings') }}
    where team_top_level = 'COGS' and is_job_confidential = false and is_archived = false
)

select * from final
