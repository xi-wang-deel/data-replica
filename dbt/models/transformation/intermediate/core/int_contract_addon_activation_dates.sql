-- int_contract_addon_activation_dates.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with coworking_accesses as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_id,
        coworking.coworking_accesses_id::string as product_id,
        'coworking_accesses' as product_type,
        'ongoing' as service_type,
        coalesce(coworking.cancelled_at is null, false) as is_active,
        coworking.activated_at::timestamp_ntz as activated_at,
        coworking.cancelled_at::timestamp_ntz as deactivated_at
    from {{ ref('stg_deel_public__coworking_accesses') }} as coworking
        left join {{ ref('stg_deel_public__contract') }} as contract
            on coworking.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where coworking.activated_at is not null
),

ndas as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_id,
        fact_ndas.nda_id::string as product_id,
        'nda' as product_type,
        'one_off' as service_type,
        coalesce(current_date > greatest(fact_ndas.client_signed_at, fact_ndas.contractor_signed_at), false) as is_active,
        greatest(fact_ndas.client_signed_at::timestamp_ntz, fact_ndas.contractor_signed_at::timestamp_ntz) as activated_at,
        null as deactivated_at
    from
        {{ ref('stg_deel_public__ndas') }} as fact_ndas
        left join {{ ref('stg_deel_public__contract') }} as contract
            on fact_ndas.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where fact_ndas.contract_id is not null
),

dpas as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_id,
        fact_dpas.dpa_agreement_id::string as product_id,
        'dpa' as product_type,
        'ongoing' as service_type,
        iff(
            current_date between fact_dpas.contractor_signed_at and iff(fact_dpas.status = 'cancelled', fact_dpas.updated_at, current_date),
            true,
            false
        ) as is_active,
        fact_dpas.contractor_signed_at::timestamp_ntz as activated_at,
        iff(fact_dpas.status = 'cancelled', fact_dpas.updated_at::date, current_date)::timestamp_ntz as deactivated_at
    from
        {{ ref('stg_deel_public__dpa_agreements') }} as fact_dpas
        left join {{ ref('stg_deel_public__contract') }} as contract
            on fact_dpas.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where fact_dpas.contract_id is not null
),

hofy as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_id,
        fact_hofy.hofy_equipment_id::string as product_id,
        'hofy' as product_type,
        'ongoing' as service_type,
        coalesce(current_date > fact_hofy.delivered_at and fact_hofy.collection_requested_at is null, false) as is_active,
        fact_hofy.delivered_at::timestamp_ntz as activated_at,
        fact_hofy.collection_requested_at::timestamp_ntz as deactivated_at
    from
        {{ ref('stg_deel_public__hofy_equipment') }} as fact_hofy
        left join {{ ref('stg_deel_public__contract') }} as contract
            on fact_hofy.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where fact_hofy.contract_id is not null
),

provided_equipment as (
    select
        equipment.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        equipment.contract_id,
        equipment.equipment_id::string as product_id,
        'provided_equipment' as product_type,
        'ongoing' as service_type,
        coalesce(
            current_date > equipment.equipment_usage_created_at and equipment.equipment_usage_ended_at is null, false
        ) as is_active,
        equipment.equipment_usage_created_at::timestamp_ntz as activated_at,
        equipment.equipment_usage_ended_at::timestamp_ntz as deactivated_at
    from
        {{ ref('int_provided_equipments') }} as equipment
        left join {{ ref('stg_deel_public__contract') }} as contract
            on equipment.contract_id = contract.contract_id
    where equipment.contract_id is not null
),

travel_insurance as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_id,
        fact_travel_ins.travel_insurance_id::string as product_id,
        'travel_insurance' as product_type,
        'ongoing' as service_type,
        coalesce(current_date > fact_travel_ins.activated_at and fact_travel_ins.cancelled_at is null, false) as is_active,
        fact_travel_ins.activated_at::timestamp_ntz as activated_at,
        fact_travel_ins.cancelled_at::timestamp_ntz as deactivated_at
    from
        {{ ref('stg_deel_public__travel_insurances') }} as fact_travel_ins
        left join {{ ref('stg_deel_public__contract') }} as contract
            on fact_travel_ins.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where fact_travel_ins.contract_id is not null
),

background_checks as (
    select
        fact_bc.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_id,
        fact_bc.background_check_id::string as product_id,
        'background_check' as product_type,
        'one_off' as service_type,
        coalesce(current_date > fact_bc.created_at, false) as is_active,
        fact_bc.created_at::timestamp_ntz as activated_at,
        null as deactivated_at
    from
        {{ ref('stg_deel_verifications__background_checks') }} as fact_bc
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
        coalesce(benefits.ended_or_opted_out_at is null and current_date > benefits.enrolled_at, false) as is_active,
        benefits.enrolled_at::timestamp_ntz as activated_at,
        benefits.ended_or_opted_out_at::timestamp_ntz as deactivated_at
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
        shield.contract_id::string as product_id,
        'shield' as product_type,
        'ongoing' as service_type,
        coalesce(shield.ended_at is null and current_date > shield.activated_at, false) as is_active,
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


premium as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        premium.contract_id,
        null as product_id,
        'premium' as product_type,
        'ongoing' as service_type,
        coalesce(max(premium.deactivated_at is null) and current_date > max(premium.activated_at), false) as is_active,
        max(premium.activated_at::timestamp_ntz) as activated_at,
        max(coalesce(premium.deactivated_at::timestamp_ntz, '9999-01-01')) as deactivated_at
    from
        {{ ref('int_premium_activity') }} as premium
        left join {{ ref('stg_deel_public__contract') }} as contract
            on premium.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where premium.contract_id is not null
    group by all
),

ic_has_health_insurance as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        health_ins.contract_id,
        health_ins.health_insurance_enrollment_id::string as product_id,
        'ic_health_insurance' as product_type,
        'ongoing' as service_type,
        coalesce(max(health_ins.cancelled_at is null) and current_date > max(health_ins.start_date), false) as is_active,
        max(health_ins.start_date::timestamp_ntz) as activated_at,
        max(coalesce(health_ins.cancelled_at::timestamp_ntz, '9999-01-01')) as deactivated_at
    from
        {{ ref('stg_deel_public__health_insurance_enrollments') }} as health_ins
        left join {{ ref('stg_deel_public__contract') }} as contract
            on health_ins.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where
        health_ins.contract_id is not null
        and health_ins.status != 'INVITED'
    group by all
),

unioned_addons as (

    select *
    from coworking_accesses

    union all

    select *
    from ndas

    union all

    select *
    from dpas

    union all

    select *
    from hofy

    union all

    select *
    from provided_equipment

    union all

    select *
    from travel_insurance

    union all

    select *
    from background_checks

    union all

    select *
    from benefits

    union all

    select *
    from shield


    union all

    select *
    from premium

    union all

    select *
    from ic_has_health_insurance

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['contract_id', 'product_id' ,'product_type']) }} as unique_key,
        *,
        coalesce(deactivated_at, current_date()) as deactivated_at_clean
    from unioned_addons
)

select *
from final
