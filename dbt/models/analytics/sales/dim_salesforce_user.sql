-- dim_salesforce_user.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['salesforce'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with salesforce_users as (
    select *
    from {{ ref('active_salesforce_users') }}
),

deel_pto_employee_status as (
    select *
    from {{ ref('deel_pto_employee_status') }}
),

final as (
    select
    -- IDs
        su.user_id,
        su.manager_id,
        su.user_role_id,

    -- Strings
        su.user_name,
        su.user_email,
        su.title,
        su.team,
        su.department,
        su.sub_department,
        su.segment,
        su.region,
        su.sub_region,
        su.sales_lead,
        su.user_timezone,
        su.role,
        su.deel_department,
        su.seniority_level,
        su.manager_name,
        su.products,
        su.region_tier,
        su.country,

    -- numerics

    -- booleans
        su.is_active,
        su.is_manager,
        dpes.is_on_pto_now,
        dpes.was_on_pto_in_past_2_days,
        dpes.has_pto_in_next_5_days,

    -- Dates
        su.created_date,
        dpes.first_past_pto_date,
        dpes.first_future_pto_date
    -- Timestamps

    -- Semi-structured data

    from salesforce_users as su
        left join deel_pto_employee_status as dpes
            on dpes.employee_deel_email = su.user_email
)

select *
from final
