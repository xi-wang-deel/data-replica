-- int_assignment_definitions.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with assignment_definitions as (
    select
        *,
        array_remove(
            array_remove(mandatory_countries, 'EOR'::variant),
            'GPA'::variant
        ) as mandatory_countries_cleaned,
        array_remove(
            array_remove(non_mandatory_countries, 'EOR'::variant),
            'GPA'::variant
        ) as non_mandatory_countries_cleaned,
        array_contains('EOR'::variant, mandatory_countries) as is_mandatory_in_eor_countries,
        array_contains('GPA'::variant, mandatory_countries) as is_mandatory_in_gp_countries,
        array_contains('EOR'::variant, non_mandatory_countries) as is_non_mandatory_in_eor_countries,
        array_contains('GPA'::variant, non_mandatory_countries) as is_non_mandatory_in_gp_countries
    from {{ ref('stg_deel_public__admin_team_assignment_definitions') }}
),

admin_teams as (
    select *
    from {{ ref('stg_deel_public__admin_teams') }}
),

eor_countries_active as ( -- get the countries where EOR is active, established here https://letsdeel.slack.com/archives/C06NMC68JV6/p1743141135992869?thread_ts=1743091288.301079&cid=C06NMC68JV6
    select array_agg(distinct country) as eor_countries_array
    from {{ ref('stg_deel_public_eor__eors') }}
),

gp_countries_active as ( -- get the countries where GP is active,this is based on the logic in this dash https://deel.cloud.looker.com/dashboards/3895?Rule%20Type=GP%20Activation%20v2
    select array_agg(distinct country_code) as gp_countries_array
    from
        {{ ref('int_deel_engine_rules') }} as rules
        left join {{ ref('int_deel_engine_rule_outputs') }} as output
            on rules.rule_id = output.rule_id
    where
        rules.rule_type = 'GP Activation v2'
        and rules.status = 'Active'
        and output.rule_output_value in ('Yes, through Deel', 'Yes, through ICP/Affiliate')
),

country_requirements as (
    /*
     This CTE creates arrays that take EOR and GP active countries into account, so we can combine all countries together
     */
    select
        a.assignment_id,
        a.mandatory_countries_cleaned, -- keep this to catch any countries individually selected
        iff(a.is_mandatory_in_eor_countries, eor.eor_countries_array, array_construct()) as eor_mandatory_countries,
        iff(a.is_mandatory_in_gp_countries, gp.gp_countries_array, array_construct()) as gp_mandatory_countries,
        a.non_mandatory_countries_cleaned, -- keep this to catch any countries individually selected
        iff(a.is_non_mandatory_in_eor_countries, eor.eor_countries_array, array_construct()) as eor_non_mandatory_countries,
        iff(a.is_non_mandatory_in_gp_countries, gp.gp_countries_array, array_construct()) as gp_non_mandatory_countries
    from
        assignment_definitions as a
        inner join eor_countries_active as eor
        inner join gp_countries_active as gp
),

final as (
    select
        -- IDs
        a.assignment_id,
        a.admin_team_id,

        -- Strings
        a.assignment_name,
        a.assignment_category,
        t.admin_team_name as assignment_team,

        -- Numerics
        -- Booleans
        a.is_required_for_country_assignments,
        a.is_required_for_eor_entity_assignments,
        a.is_required_for_gp_entity_assignments,
        a.is_mandatory_in_eor_countries,
        a.is_mandatory_in_gp_countries,
        a.is_non_mandatory_in_eor_countries,
        a.is_non_mandatory_in_gp_countries,
        -- Dates
        -- Timestamps
        a.created_at,
        a.updated_at,

        -- Semi structured
        array_distinct( -- create an array containing distinct countries across EOR, GP and individually selected
            array_flatten(
                array_construct(
                    cr.non_mandatory_countries_cleaned, cr.eor_non_mandatory_countries, cr.gp_non_mandatory_countries
                )
            )
        ) as non_mandatory_countries,
        array_distinct( -- create an array containing distinct countries across EOR, GP and individually selected
            array_flatten(
                array_construct(
                    cr.mandatory_countries_cleaned, cr.eor_mandatory_countries, cr.gp_mandatory_countries
                )
            )
        ) as mandatory_countries

    from
        assignment_definitions as a

        left join admin_teams as t
            on a.admin_team_id = t.admin_team_id

        left join country_requirements as cr
            on a.assignment_id = cr.assignment_id
)

select *
from final
