-- dim_gp_employments.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with gp_employments as (
    select *
    from {{ ref('int_gp_employments_enriched') }}
),

onboarding_completed_at as (
    select -- get unique rows and types for each Profile_id. There are many IDs in the original table for the same profile and step.
        pe.profile_event_id,
        pe.profile_id,
        trim(pe.payload['current'], '"') as current_step,
        pe.created_at as onboarding_completed_at
    from {{ ref('stg_deel_public__profile_events') }} as pe
    where
        type = 'onboarding.step_completed'
        and pe.created_at > '2022-07-07 06:00:00.000000000' -- datetime of implementing the onboarding steps
        and current_step = 'ONBOARDING_COMPLETED'
    qualify row_number() over (partition by pe.profile_id, current_step order by profile_event_id asc) = 1
),

gp_contracts as (
    select
        fc.contract_oid,
        fc.contractor_profile_id,
        fc.status,
        fc.organization_id,
        fc.name,
        o.onboarding_completed_at,
        fc.created_at,
        fc.completion_date
    from
        {{ ref('fact_contracts') }} as fc
        left join onboarding_completed_at as o
            on o.profile_id = fc.contractor_profile_id
    where fc.contract_type = 'global_payroll'
),

final as (
    select
        -- IDs
        gp_employments.employment_id,
        gp_employments.contract_oid,
        gp_employments.payroll_legal_entity_id,
        gp_employments.gp_contract_id,
        gp_employments.client_team_id,
        gp_contracts.organization_id,
        gp_contracts.contractor_profile_id,

        -- Strings
        gp_contracts.status as contract_status,
        /* custom logic in upstream model to reflect gp contract status in reality based on payroll events
           to be replaced by original contract status in contracts table after product fixes the gap */
        gp_employments.actual_contract_status,
        gp_contracts.name as name,
        gp_employments.employee_number,

        -- Numerics
        gp_employments.registration_lead_time,

        -- Booleans
        gp_employments.is_payroll_entity_setting_active,
        gp_employments.is_migrated_from_previous_payroll_provider,
        gp_employments.is_registered_by_icp,

        -- Dates
        gp_contracts.created_at as contract_created_at,
        gp_employments.starter_cycle_start_date,
        gp_employments.leaver_cycle_start_date,
        gp_employments.first_cycle_generated_start_date,
        gp_employments.last_cycle_generated_start_date,
        gp_employments.onboarding_due_date,
        gp_contracts.onboarding_completed_at,
        gp_contracts.completion_date

    from gp_employments
    left join gp_contracts
        on gp_employments.contract_oid = gp_contracts.contract_oid
)

select *
from final
