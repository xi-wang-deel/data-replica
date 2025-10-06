--int_organization_product_activations.sql

{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    tags = ['hourly', 'onboarding']
  )
}}

with
-- Activation data for all contract-based products
core_product_activations as (
    select
        organization_id::varchar as organization_id,
        product_activated,
        min(activated_at::date) as first_activation_date,
        count(distinct contract_id) as activated_contracts

    from (
        select
            organization_id,
            contract_id,
            activated_at,
            case
                when contract_type_main = 'gp' then 'GLOBAL_PAYROLL'
                when contract_type_main = 'ic' then 'CONTRACTOR_MANAGEMENT'
                when contract_type_main = 'eor' then 'EMPLOYER_OF_RECORD'
                when contract_type_main = 'peo' then 'PEO'
            end as product_activated
        from
            {{ ref('int_contracts') }}
        where
            contract_type_main in ('gp', 'ic', 'eor', 'peo')

        union all

        select
            organization_id,
            contract_id,
            activated_at,
            'BENEFITS' as product_activated
        from
            {{ ref('int_contracts') }}
        where
            has_benefits = true

        union all

        select
            organization_id,
            contract_id,
            activated_at,
            'MOBILITY' as product_activated
        from
            {{ ref('int_contracts') }}
        where
            has_mobility_management_fee_subscription = true
    ) as unpivoted_contracts

    where
        activated_at is not null
    group by
        all
),

-- Activation data for Deel HR
deel_hr_activations as (

    select
        organization_id::varchar as organization_id,
        'DEEL_HR' as product_activated,
        min(reporting_date::date) as first_activation_date,
        0 as activated_contracts
    from
        {{ ref('int_organization_deelhr_daily') }}
    where
        has_setup_moment_on_date
    group by
        1, 2
),

-- Activation data for Deel Engage
deel_engage_activations as (
    select
        organization_id::varchar as organization_id,
        'DEEL_ENGAGE' as product_activated,
        min(reporting_date) as first_activation_date,
        0 as activated_contracts
    from {{ ref('int_organization_engage_daily') }}
    where is_deel_engage_enabled
    group by all
),

-- Union all activation sources
unioned_activations as (

    select * from core_product_activations
    union all
    select * from deel_hr_activations
    union all
    select * from deel_engage_activations

),

-- Aggregate activations to one row per organization
final as (

    select
        organization_id,
        -- First activation dates
        min(case when product_activated = 'DEEL_HR' then first_activation_date end) as first_deel_hr_activation_date,
        min(case when product_activated = 'CONTRACTOR_MANAGEMENT' then first_activation_date end) as first_ic_activation_date,
        min(case when product_activated = 'EMPLOYER_OF_RECORD' then first_activation_date end) as first_eor_activation_date,
        min(case when product_activated = 'GLOBAL_PAYROLL' then first_activation_date end) as first_gp_activation_date,
        min(case when product_activated = 'DEEL_ENGAGE' then first_activation_date end) as first_deel_engage_activation_date,
        min(case when product_activated = 'PEO' then first_activation_date end) as first_peo_activation_date,
        min(case when product_activated = 'BENEFITS' then first_activation_date end) as first_benefits_activation_date,
        min(case when product_activated = 'MOBILITY' then first_activation_date end) as first_mobility_activation_date,

        -- Number of activated contracts
        sum(case when product_activated = 'CONTRACTOR_MANAGEMENT' then activated_contracts end) as activated_ic_contracts,
        sum(case when product_activated = 'EMPLOYER_OF_RECORD' then activated_contracts end) as activated_eor_contracts,
        sum(case when product_activated = 'GLOBAL_PAYROLL' then activated_contracts end) as activated_gp_contracts,
        sum(case when product_activated = 'PEO' then activated_contracts end) as activated_peo_contracts,
        sum(case when product_activated = 'BENEFITS' then activated_contracts end) as activated_benefits_contracts,
        sum(case when product_activated = 'MOBILITY' then activated_contracts end) as activated_mobility_contracts

    from
        unioned_activations
    where organization_id is not null
    group by
        all
)

select *
from final
