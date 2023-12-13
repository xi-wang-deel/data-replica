-- int_contract_addon_activation_dates.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with we_work as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_id,
        wework.wework_id::string as product_id,
        'we_work' as product_type,
        'ongoing' as service_type,
        coalesce(wework.cancelled_at is null, false) as is_active,
        wework.activated_at::timestamp_ntz as activated_at,
        wework.cancelled_at::timestamp_ntz as deactivated_at
    from {{ ref('stg_deel_public__wework_access') }} as wework
        left join {{ ref('stg_deel_public__contract') }} as contract
            on wework.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where wework.activated_at is not null
),

ndas as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_id,
        fact_ndas.nda_id::string as product_id,
        'nda' as product_type,
        'one_off' as service_type,
        null as is_active,
        fact_ndas.created_at::timestamp_ntz as activated_at,
        null as deactivated_at
    from
        {{ ref('stg_deel_public__ndas') }} as fact_ndas
        left join {{ ref('stg_deel_public__contract') }} as contract
            on fact_ndas.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where fact_ndas.contract_id is not null
),

hofy as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_id,
        fact_hofy.hofy_equipment_id::string as product_id,
        'hofy' as product_type,
        'ongoing' as service_type,
        null as is_active,
        fact_hofy.created_at::timestamp_ntz as activated_at,
        null as deactivated_at
    from
        {{ ref('stg_deel_public__hofy_equipment') }} as fact_hofy
        left join {{ ref('stg_deel_public__contract') }} as contract
            on fact_hofy.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where fact_hofy.contract_id is not null
),

background_checks as (
    select
        fact_bc.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_id,
        fact_bc.background_check_id::string as product_id,
        'background_check' as product_type,
        'one_off' as service_type,
        null as is_active,
        fact_bc.created_at::timestamp_ntz as activated_at,
        null as deactivated_at
    from
        {{ ref('stg_deel_public__background_checks') }} as fact_bc
        left join {{ ref('stg_deel_public__contract') }} as contract
            on fact_bc.contract_oid = contract.contract_oid
    where fact_bc.contract_oid is not null
),

benefits as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_id,
        benefits.ba_contract_benefit_id::string as product_id,
        'benefits' as product_type,
        'ongoing' as service_type,
        coalesce(benefits.end_at is null or benefits.end_at > current_date, false) as is_active,
        benefits.start_at::timestamp_ntz as activated_at,
        benefits.end_at::timestamp_ntz as deactivated_at
    from
        {{ ref('int_ba_benefits') }} as benefits
        left join {{ ref('stg_deel_public__contract') }} as contract
            on benefits.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where benefits.contract_id is not null
),

shield as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_id,
        shield.shield_agreement_datum_id::string as product_id,
        'shield' as product_type,
        'ongoing' as service_type,
        coalesce(shield.ended_at is null, false) as is_active,
        shield.activated_at::timestamp_ntz as activated_at,
        shield.ended_at::timestamp_ntz as deactivated_at
    from
        {{ ref('int_shield_contracts') }} as shield
        left join {{ ref('stg_deel_public__contract') }} as contract
            on shield.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where shield.contract_id is not null
),

unioned_addons as (

    select *
    from we_work

    union all

    select *
    from ndas

    union all

    select *
    from hofy

    union all

    select *
    from background_checks

    union all

    select *
    from benefits

    union all

    select *
    from shield

),

final as (
    select
        *,
        case
            when service_type = 'ongoing' then coalesce(deactivated_at, current_date())
            when service_type = 'one_off' then activated_at
        end as deactivated_at_clean
    from unioned_addons
)

select *
from final
