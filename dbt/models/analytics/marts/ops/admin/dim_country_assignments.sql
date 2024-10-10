-- dim_country_assignments

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['hourly']
) }}

with country_assignments as (
    select *
    from {{ ref('int_country_assignments') }}
),

admin_profiles as (
    select *
    from {{ ref('stg_deel_public__admin_profile') }}
),

contracts as (
    select
        employment_country,
        count_if(contract_type_main = 'gp') as gp_active_contracts,
        count_if(contract_type_main = 'eor') as eor_active_contracts,
        count_if(contract_type_main = 'ic') as ic_active_contracts,
        count_if(contract_type_main = 'peo') as peo_active_contracts

    from {{ ref('int_contracts') }}

    where is_active_now = true

    group by 1
),

final as (
    select
        -- IDs
        a.country_assignment_id,
        a.assignment_id,
        a.admin_profile_id,
        a.admin_team_id,
        p.user_id as assigned_user_id,

        -- Strings
        a.country_code,
        a.assigned_role,
        a.assigned_role_category,
        a.assigned_role_team,
        p.admin_profile_email as assigned_email,
        p.admin_profile_full_name as assigned_full_name,

        -- Numerics
        coalesce(c.gp_active_contracts, 0) as gp_active_contracts,
        coalesce(c.eor_active_contracts, 0) as eor_active_contracts,
        coalesce(c.ic_active_contracts, 0) as ic_active_contracts,
        coalesce(c.peo_active_contracts, 0) as peo_active_contracts,

        -- Booleans
        a.is_assignment_required,
        p.is_admin_profile_active as is_assigned_profile_active,
        -- Dates
        -- Timestamps
        a.country_assignment_created_at,
        a.country_assignment_updated_at
        -- Semi-structured data

    from
        country_assignments as a

        left join admin_profiles as p
            on a.admin_profile_id = p.admin_profile_id

        left join contracts as c
            on a.country_code = c.employment_country
)

select *
from final
