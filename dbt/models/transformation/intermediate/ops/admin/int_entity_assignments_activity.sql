-- int_entity_assignments_activity.sql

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

entity_assignments as (
    select *
    from {{ ref('stg_deel_public__admin_profile_entities') }}
    where is_entity_profile_assignment_active = true
),

legal_entities as (
    select *
    from {{ ref('stg_deel_public__legal_entities') }}
),

admin_profiles as (
    select *
    from {{ ref('stg_deel_public__admin_profile') }}
),

assignment_definitions as (
    select *
    from {{ ref('int_assignment_definitions') }}
),

final as (
    select

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['d.date', 'e.entity_assignment_id']) }} as pk,

        -- IDs
        e.entity_assignment_id,
        e.legal_entity_id,
        e.admin_profile_id,
        e.assignment_id,
        p.user_id as assigned_user_id,
        e.entity_role_profile_unique_key,

        -- Strings
        e.entity_assignment_type,
        a.assignment_name as assigned_role,
        a.assignment_category as assigned_role_category,
        a.assignment_team as assigned_role_team,
        l.country_code as entity_country_code,
        l.name as entity_name,
        p.admin_profile_email as assigned_email,
        p.admin_profile_full_name as assigned_full_name,

        -- Numerics

        -- Booleans
        p.is_admin_profile_active as is_assigned_profile_active,
        case
            when e.entity_assignment_type = 'EOR' then a.is_required_for_eor_entity_assignments
            when e.entity_assignment_type = 'GP' then a.is_required_for_gp_entity_assignments
            else false
        end as is_assignment_required,
        (e.entity_role_profile_order_desc = 1 and e.valid_to is null) as is_most_recent_non_deleted,
        (d.date = current_date and is_most_recent_non_deleted) as is_current_state,
        d.is_month_last_day_or_now,

        -- Dates
        d.date as calendar_activity_date,

        -- Timestamps
        e.created_at as entity_assignment_created_at,
        e.updated_at as entity_assignment_updated_at

        -- Semi-structured data

    from
        dates as d
        inner join entity_assignments as e
            on
                d.date >= e.valid_from::date
                and d.date < coalesce(e.valid_to::date, dateadd(d, 1, current_date))

        left join legal_entities as l
            on e.legal_entity_id = l.legal_entity_id

        left join assignment_definitions as a
            on e.assignment_id = a.assignment_id

        left join admin_profiles as p
            on e.admin_profile_id = p.admin_profile_id
)

select *
from final
