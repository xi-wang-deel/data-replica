-- int_country_role_requirements.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with assignment_definitions as (
    select *
    from {{ ref('int_assignment_definitions') }}
),

countries_with_contracts as (
    select
        employment_country,
        count(*) as active_contracts

    from {{ ref('int_contracts') }}

    where is_active_now = true

    group by 1
),

country_requirements as (
/*
    This CTE creates a combination of role x country for each active country and each available role.
    The output is one row per country per assignment_id and the boolean indicates whether the role is required or not.
    */
    select
        'country' as assignment_type,
        c.employment_country as country_code,
        a.assignment_id,
        a.is_required_for_country_assignments as is_required
    from
        countries_with_contracts as c

        inner join assignment_definitions as a -- no join clause as we want to join each country with each role
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['r.assignment_id', 'r.country_code']) }} as unique_key,
        r.assignment_id,

        -- Strings
        r.country_code,
        a.assignment_name,
        a.assignment_team,
        r.assignment_type,

        -- Numerics
        -- Booleans
        r.is_required
        -- Dates
        -- Timestamps

    from
        country_requirements as r

        left join assignment_definitions as a
            on r.assignment_id = a.assignment_id
)

select *
from final
