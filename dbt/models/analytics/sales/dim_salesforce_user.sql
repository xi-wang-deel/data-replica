{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "sales",
    tags = ["salesforce"]
) }}

select
    u.user_id,
    u.created_date,
    u.manager_id,
    u.manager_name,
    u.user_role_id,
    u.user_name,
    u.user_email,
    u.title,
    u.team,
    u.department,
    u.sub_department,
    u.segment,
    u.region,
    u.sub_region,
    u.sales_lead,
    u.user_timezone,
    u.is_active
from {{ ref('active_salesforce_users') }} as u
