-- dim_internal_employees.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_employment',
    tags = ['daily']
) }}


with contracts as (
    select
        cs.contractor_profile_id,
        cs.contract_oid,
        cs.status,
        cs.name as employee_name,
        cs.contract_type,
        cs.country,
        cs.created_at,
        bt.organization_id
    from {{ ref('stg_deel_public__contract') }} as cs
        left join {{ ref('base_team') }} as bt
            on cs.team_id = bt.team_id
),

organizations as (
    select
        organization_id,
        name as entity_name
    from {{ ref('base_organization') }}
),

profiles as (
    select profile_id
    from {{ ref('stg_deel_public__profile') }}
),

final as (
    select
    -- IDs
    c.contract_oid,
    c.contractor_profile_id,
    do.organization_id,
    -- Strings
    do.entity_name,
    c.status,
    c.employee_name,
    c.contract_type,
    c.country,
    -- Numerics
    -- Booleans
    -- Dates
    c.created_at
    -- Timestamps
from contracts as c
    left join organizations as do
        on do.organization_id = c.organization_id
    left join profiles p
        on p.profile_id = c.contractor_profile_id
where do.entity_name = ('Deel (Master Org)')
    and c.status = 'in_progress'
)

select *
from final
