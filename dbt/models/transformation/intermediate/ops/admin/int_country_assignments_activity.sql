-- int_country_assignments_activity.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with dates as (
    select *
    from
        {{ ref('int_date') }}
    where
        date <= current_date()
),

country_assignments as (
    select *
    from {{ ref('stg_deel_public__country_assignments') }}
    where is_country_profile_assignment_active = true
),

assignment_definitions as (
    select *
    from {{ ref('int_assignment_definitions') }}
),

admin_profiles as (
    select *
    from {{ ref('stg_deel_public__admin_profile') }}
),

slack_profiles as (
    select *
    from {{ ref('stg_slack_deel__users') }}
),

final as (
    select

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['d.date', 'c.country_role_profile_unique_key']) }} as pk,

        -- IDs
        c.country_assignment_id,
        c.assignment_id,
        c.admin_profile_id,
        a.admin_team_id,
        p.user_id as assigned_user_id,
        c.country_role_profile_unique_key,

        -- Strings
        c.country_code,
        a.assignment_name as assigned_role,
        a.assignment_category as assigned_role_category,
        a.assignment_team as assigned_role_team,
        p.admin_profile_email as assigned_email,
        p.admin_profile_full_name as assigned_full_name,
        sp.slack_user_id as assigned_slack_user_id,

        -- Numerics

        -- Booleans
        a.is_required_for_country_assignments as is_assignment_required,
        p.is_admin_profile_active as is_assigned_profile_active,
        (c.country_role_profile_order_desc = 1 and c.valid_to is null) as is_most_recent_non_deleted,
        (d.date = current_date and is_most_recent_non_deleted) as is_current_state,
        d.is_month_last_day_or_now,

        -- Dates
        d.date as calendar_activity_date,

        -- Timestamps
        c.created_at as country_assignment_created_at,
        c.updated_at as country_assignment_updated_at

        -- Semi-structured data

    from
        dates as d
        inner join country_assignments as c
            on
                d.date >= c.valid_from::date
                and d.date < coalesce(c.valid_to::date, dateadd(d, 1, current_date))
        left join admin_profiles as p
            on c.admin_profile_id = p.admin_profile_id
        left join assignment_definitions as a
            on c.assignment_id = a.assignment_id
        left join slack_profiles as sp
            on p.admin_profile_email =  sp.profile_email
)

select *
from final
