-- dim_payroll_employments.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'employment_id',
    schema = 'payroll',
    tags = ['hourly']
) }}

/* employment have data for GP, PEO and EOR contracts */
with employments as (
    select *
    from {{ ref('int_deel_employment_enriched') }}
),

contracts as (
    select *
    from {{ ref('int_contracts') }}
    where contract_type in ('global_payroll', 'eor', 'peo')
),

active_contracts as (
    select
        contract_oid,
        is_active_now
    from {{ ref('int_contract_milestone_dates') }}
),

base_eor_contracts as (
    select
        contract_id,
        pay_day as eor_pay_day
    from
        {{ ref('int_eor_contracts') }}
),

/* only for GP and EOR contracts */
onboarding_integration as (
    select
        contract_oid,
        created_at as synced_at,
        vendor
    from {{ ref('stg_deel_payroll_data_sync_hub__synced_entities') }}
    where entity_type = 'contract'
    /* getting the most recent vendor and synced_at date for each contract OID */
    qualify row_number() over (partition by contract_oid order by created_at desc) = 1
),

final as (
    select
        -- IDs
        employments.employment_id,
        employments.contract_oid,
        employments.payroll_legal_entity_id,
        employments.contract_id,
        employments.client_team_id,
        contracts.organization_id,

        -- Strings
        contracts.status as contract_status,
        active_contracts.is_active_now,
        contracts.contract_type,
        contracts.contract_country as country,
        onboarding_integration.vendor,

        -- Numerics
        base_eor_contracts.eor_pay_day,

        -- Booleans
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
        employments.registered_by_icp_date,
        onboarding_integration.synced_at::date as synced_date,
        employments.employment_created_at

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
