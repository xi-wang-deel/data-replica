{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "sales",
    tags = ["salesforce"]
) }}

with base as (
    select
    -- IDs
        user_id,
        manager_id,
        user_role_id,

    -- Strings
        user_name,
        user_email,
        title,
        team,
        department,
        sub_department,
        segment,
        region,
        sub_region,
        sales_lead,
        user_timezone,
        role,
        deel_department,
        seniority_level,
        manager_name,
        products,
        region_tier,
        country,

    -- numerics

    -- booleans
        is_active,
        is_manager,

    -- Dates
        created_date

    -- Timestamps

    -- Semi-structured data

    from {{ ref('active_salesforce_users') }}
)

    select * from base

