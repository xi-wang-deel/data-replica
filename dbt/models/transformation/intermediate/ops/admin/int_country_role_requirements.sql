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
        count(*) as active_contracts,
        count_if(contract_type_main = 'gp') as gp_active_contracts,
        count_if(contract_type_main = 'eor') as eor_active_contracts,
        count_if(contract_type_main = 'ic') as ic_active_contracts,
        count_if(contract_type_main = 'peo') as peo_active_contracts

    from {{ ref('int_contracts') }}

    where is_active_now = true and employment_country is not null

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
        case
            when array_size(a.non_mandatory_countries) = 0
                then true -- available for all countries
            else array_contains(c.employment_country::variant, a.non_mandatory_countries) -- if only available in some countries then check which
        end as is_available_in_country,
        case
            when array_size(a.mandatory_countries) = 0
                then true
            else array_contains(c.employment_country::variant, a.mandatory_countries)
        end as is_required_in_country,
        (
            a.is_required_for_country_assignments and is_required_in_country
        ) as is_required, -- checks whether the role is required for countries AND if its only required for specific countries. For specific countries, only return relevant countries, else return all.
        c.gp_active_contracts,
        c.eor_active_contracts,
        c.ic_active_contracts,
        c.peo_active_contracts
    from
        countries_with_contracts as c

        inner join assignment_definitions as a -- no join clause as we want to join each country with each role

    where is_available_in_country = true or is_required_in_country = true -- filters for roles that are only available in certain countries eg PEO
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
        r.gp_active_contracts,
        r.eor_active_contracts,
        r.ic_active_contracts,
        r.peo_active_contracts,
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
