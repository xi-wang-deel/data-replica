-- dim_entity_role_requirements.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['hourly']
) }}

-- TODO: make this an int model when legal entities are refactored.
--  At the moment, can't reference dim_payroll_entities in order to get the expected active entities

with assignment_definitions as (
    select *
    from {{ ref('int_assignment_definitions') }}
),

active_entities as (
    select *
    from {{ ref('dim_payroll_entities') }}
    where
        is_payroll_entity_setting_active
        and experience_type in ('GP', 'EOR')
),

gp_entity_requirements as (
    select distinct
        'gp' as assignment_type,
        e.payroll_legal_entity_id::string as payroll_legal_entity_id,
        a.assignment_id,
        a.is_required_for_gp_entity_assignments as is_required
    from
        active_entities as e

        inner join assignment_definitions as a

    where
        e.experience_type = 'GP'
),

eor_entity_requirements as (
    select distinct
        'eor' as assignment_type,
        e.payroll_legal_entity_id::string as payroll_legal_entity_id,
        a.assignment_id,
        a.is_required_for_eor_entity_assignments as is_required
    from
        active_entities as e

        inner join assignment_definitions as a

    where
        e.experience_type = 'EOR'
),

joined_requirements as (
    select * from gp_entity_requirements
    union all
    select * from eor_entity_requirements
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['r.assignment_id', 'r.payroll_legal_entity_id']) }} as unique_key,
        r.assignment_id,

        -- Strings
        r.payroll_legal_entity_id,
        a.assignment_name,
        a.assignment_category,
        a.assignment_team,
        r.assignment_type,

        -- Numerics
        -- Booleans
        r.is_required
        -- Dates
        -- Timestamps

    from
        joined_requirements as r

        left join assignment_definitions as a
            on r.assignment_id = a.assignment_id
)

select *
from final
