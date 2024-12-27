-- fact_prms_capacity_per_country_activity

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['daily']
) }}

with country_assignments_activity as (
    select *
    from {{ ref('int_country_assignments_activity') }}
    where assigned_role = 'PRM'
),

prms_capacity as (
    select
        calendar_activity_date,
        is_month_last_day_or_now,
        admin_profile_id,
        assigned_email,
        assigned_full_name,
        count(distinct country_code) as total_distinct_countries_assigned,
        1 / count(distinct country_code) as prm_capacity_per_country
    from country_assignments_activity
    group by all
),

final as (
    select

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['c.calendar_activity_date', 'c.admin_profile_id', 'c.assigned_email']) }} as pk,

        -- IDs
        c.admin_profile_id,

        -- Strings
        c.assigned_email,
        c.assigned_full_name,
        c.total_distinct_countries_assigned,

        -- Numerics
        c.prm_capacity_per_country,

        -- Booleans
        c.is_month_last_day_or_now,

        -- Dates
        c.calendar_activity_date


        -- Timestamps

        -- Semi-structured data

    from
        prms_capacity as c
)

select *
from final
