-- dim_payroll_entities.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'payroll_settings_id',
    tags = ['hourly']
) }}

with entity_settings as (
    select *
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where
        experience_type in ('GP', 'EOR', 'PEO')
        and is_payroll_entity_setting_active
),

entities as (
    select *
    from {{ ref('dim_legal_entity') }}
),

payment_method_update as (
    select
        legal_entity_id,
        min(case when payment_method = 'DEEL' then updated_at::date end) as switched_to_deel_payment_date
    from entities
    group by 1
),

active_entities as (
    select distinct payroll_legal_entity_id
    from {{ ref('fact_payroll_entities_activity') }}
    where
        experience_type in ('GP', 'EOR', 'PEO')
        --just incase there is a delay in refresh at midnight
        and date = current_date - 1
),

payroll_comp as (
    select
        payroll_legal_entity_id,
        min(entity_mapped_at) as first_entity_mapped_at
    from {{ ref('fact_payroll_components') }}
    where entity_mapped_at is not null
    group by 1
),

flag_regular_cycle_closed as (
    select distinct payroll_legal_entity_id
    from {{ ref('int_payroll_events') }}
    where
        cycle_state = 'CLOSED'
        and payroll_event_type = 'REGULAR'
),

expenses_component_mapping as (
    select
        lec.legal_entity_id,
        max_by(lec.last_updated_by_id, updated_at) as expenses_categories_last_updated_by_id,
        max(lec.updated_at) as expenses_categories_last_updated_at,
        count(*) as count_expenses_categories_mapped,
        case
            when count_expenses_categories_mapped = 66 then 'MAPPED'
            when count_expenses_categories_mapped = 0 then 'UNMAPPED'
            else 'PARTIAL'
        end as expenses_component_mapping_status
    from {{ ref('stg_deel_adjustments__legal_entity_categories') }} as lec
    group by all
),

expenses_component_mapping_adj as (
    select
        ecm.legal_entity_id,
        ecm.expenses_categories_last_updated_by_id,
        p.email as expenses_categories_last_updated_by_email,
        p.name as expenses_categories_last_updated_by_name,
        ecm.expenses_categories_last_updated_at,
        ecm.count_expenses_categories_mapped,
        ecm.expenses_component_mapping_status
    from expenses_component_mapping as ecm
        left join {{ ref('dim_profile') }} as p
            on ecm.expenses_categories_last_updated_by_id = p.profile_id
),

final as (
    select
        -- IDs
        entity_settings.payroll_settings_id,
        entity_settings.payroll_legal_entity_id,
        entity_settings.icp_id,
        entities.organization_id,
        entity_settings.payroll_package_policy_id,
        ecm.expenses_categories_last_updated_by_id,

        -- Strings
        entity_settings.experience_type,
        entity_settings.cycle_type,
        entities.legal_entity_name,
        entities.country_code,
        entities.payment_method,
        vm.vendor,
        countries.payroll_region,
        countries.payroll_subregion,
        countries.payroll_region_tier,
        ecm.expenses_categories_last_updated_by_email,
        ecm.expenses_categories_last_updated_by_name,
        ecm.expenses_component_mapping_status,


        -- Booleans
        entity_settings.is_payroll_entity_setting_active,
        active_entities.payroll_legal_entity_id is not null as is_payroll_entity_active,
        entities.is_gp_expenses_enabled,
        vm.legal_entity_id is not null as has_payroll_vendor_integration,
        coalesce(gs.is_enabled, false) as has_contract_oid_conversion_enabled,
        /*
           Don't exist information of countries with integration enabled
               Need to be hard-coded. Provided by @luis carreon
        */
        coalesce(entities.country_code in (
            'AE', 'AU', 'BR',
            'DE', 'DK', 'EG',
            'ES', 'GB', 'IN',
            'NL', 'PH', 'SE',
            'SG', 'ZA', 'CA'
        ), false)
            as is_payroll_vendor_integration_supported,
        coalesce(payroll_comp.first_entity_mapped_at is not null, false) as has_entity_payroll_component_enabled,
        rcc.payroll_legal_entity_id is not null as has_regular_cycle_closed,

        -- Dates
        payment_method_update.switched_to_deel_payment_date,

        --Numerics
        ecm.count_expenses_categories_mapped,

        -- Timestamps
        entities.created_at,
        entities.updated_at,
        vm.vendor_entity_created_at,
        payroll_comp.first_entity_mapped_at as first_mapped_to_payroll_component_at,
        ecm.expenses_categories_last_updated_at

    from entity_settings
        left join entities
            on entity_settings.payroll_legal_entity_id = entities.legal_entity_id
        left join active_entities
            on entity_settings.payroll_legal_entity_id = active_entities.payroll_legal_entity_id
        left join payment_method_update
            on entity_settings.payroll_legal_entity_id = payment_method_update.legal_entity_id
        left join {{ ref('int_vendor_entities_history') }} as vm
            on
                entity_settings.payroll_legal_entity_id::string = vm.legal_entity_id
                and vm.entity_vendor_order_desc = 1
        left join {{ ref('stg_seeds_countries') }} as countries
            on entities.country_code = countries.alpha_2
        left join {{ ref('stg_deel_payroll_g2n__g2n_settings') }} as gs
            on
                entities.legal_entity_id = gs.legal_entity_id
                and gs.g2n_setting_key = 'EMPLOYEE_ID_CONTRACT_OID_CONVERSION'
        left join payroll_comp
            on entity_settings.payroll_legal_entity_id = payroll_comp.payroll_legal_entity_id
        left join flag_regular_cycle_closed as rcc
            on entity_settings.payroll_legal_entity_id = rcc.payroll_legal_entity_id
        left join expenses_component_mapping_adj as ecm
            on entity_settings.payroll_legal_entity_id = ecm.legal_entity_id
)

select *
from final
