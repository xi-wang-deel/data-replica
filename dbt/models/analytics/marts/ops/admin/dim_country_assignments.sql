-- dim_country_assignments

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['hourly']
) }}

with country_assignments as (
    select *
    from {{ ref('int_country_assignments_activity') }}
    where
        is_current_state
),

country as (
    select
        alpha_2,
        official_name,
        webflow_name,
        name
    from {{ ref('stg_seeds_countries') }}
),

contracts as (
    select
        contract_country as employment_country,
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
        a.assigned_user_id,

        -- Strings
        a.country_code,
        cou.official_name as country_official_name,
        cou.name as country_name,
        cou.webflow_name as country_webflow_name,
        a.assigned_role,
        a.assigned_role_category,
        a.assigned_role_team,
        a.assigned_email,
        a.assigned_full_name,
        a.assigned_slack_user_id,

        -- Numerics
        coalesce(c.gp_active_contracts, 0) as gp_active_contracts,
        coalesce(c.eor_active_contracts, 0) as eor_active_contracts,
        coalesce(c.ic_active_contracts, 0) as ic_active_contracts,
        coalesce(c.peo_active_contracts, 0) as peo_active_contracts,

        -- Booleans
        a.is_assignment_required,
        a.is_assigned_profile_active,
        -- Dates
        -- Timestamps
        a.country_assignment_created_at,
        a.country_assignment_updated_at
        -- Semi-structured data

    from
        country_assignments as a

        left join contracts as c
            on a.country_code = c.employment_country
        left join country as cou
            on a.country_code = cou.alpha_2
)

select *
from final
