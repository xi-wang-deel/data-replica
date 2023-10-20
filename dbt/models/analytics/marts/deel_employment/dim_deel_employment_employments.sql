-- dim_deel_employment_employments.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "deel_employment",
    tags = ["hourly", "product"]
) }}

with employments as (
    select *
    from {{ ref('int_deel_employment_enriched') }}
),

contracts as (
    select *
    from {{ ref('fact_contracts') }}
    where contract_type in ('global_payroll', 'eor', 'peo')
),

base_eor_contracts as (
    select
        contract_id,
        pay_day as eor_pay_day
    from
        {{ ref('base_eor_contracts') }}
),

onboarding_integration as (
    select contract_oid
    from {{ ref('stg_deel_gp_integration__synced_entities') }}
),

final as (
    select
        -- IDs
        employments.employment_id,
        employments.contract_oid,
        employments.payroll_legal_entity_id,
        employments.gp_contract_id,
        employments.client_team_id,
        contracts.organization_id,

        -- Strings
        contracts.status as contract_status,
        /* custom logic in upstream model to reflect gp contract status in reality based on payroll events
           to be replaced by original contract status in contracts table after product fixes the gap */
        employments.actual_contract_status,
        contracts.contract_type,
        -- Numerics
        base_eor_contracts.eor_pay_day,

        -- Booleans
        employments.is_payroll_entity_setting_active,
        employments.is_migrated_from_previous_payroll_provider,
        employments.is_registered_by_icp,
        iff(onboarding_integration.contract_oid is not null, true, false) as is_onboarding_integrated_api,

        -- Dates
        contracts.eor_expected_pay_date,
        contracts.last_payment_at,
        employments.starter_cycle_start_date,
        employments.leaver_cycle_start_date,
        employments.first_cycle_generated_start_date,
        employments.last_cycle_generated_start_date,
        employments.registered_by_icp_date

    from employments
        left join contracts
            on employments.contract_oid = contracts.contract_oid
        left join base_eor_contracts
            on contracts.contract_id = base_eor_contracts.contract_id
        left join onboarding_integration
            on employments.contract_oid = onboarding_integration.contract_oid
)

select *
from final
