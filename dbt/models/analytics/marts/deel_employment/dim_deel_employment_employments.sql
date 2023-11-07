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

active_contracts as (
    select
        contract_oid,
        is_active_now
    from {{ ref('int_all_contracts_activation_dates') }}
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
        /* custom logic in the upstream model to reflect the correct contract status for all types of contracts */
        active_contracts.is_active_now,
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
        employments.first_cycle_start_date,
        employments.last_cycle_start_date,
        employments.registered_by_icp_date

    from employments
        left join contracts
            on employments.contract_oid = contracts.contract_oid
        left join base_eor_contracts
            on contracts.contract_id = base_eor_contracts.contract_id
        left join onboarding_integration
            on employments.contract_oid = onboarding_integration.contract_oid
        left join active_contracts
            on employments.contract_oid = active_contracts.contract_oid
)

select *
from final
