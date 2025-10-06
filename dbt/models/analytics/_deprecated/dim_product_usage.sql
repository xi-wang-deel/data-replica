-- dim_product_usage

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['daily'],
    enabled = false
  )
}}

-- This model is a Work-In-Progress. DO NOT USE

with contracts as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract_activation.contract_oid,
        contract_activation.contract_oid::string as product_id,
        'contract' as product_level,
        'contract' as product_category,
        contract_activation.contract_type_group as product_type,
        'ongoing' as service_type,
        contract_activation.is_active_now as is_active,
        contract_activation.activated_at,
        contract_activation.deactivated_at,
        coalesce(eor_contract.was_migrated_to_gp, null) as was_migrated,
        null as migrated_at,
        null as migrated_to
    from {{ ref('int_contract_milestone_dates') }} as contract_activation
        left join {{ ref('stg_deel_public__contract') }} as contract
            on contract_activation.contract_oid = contract.contract_oid
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor_contract
            on contract.contract_id = eor_contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where contract_activation.activated_at is not null
),

deel_hr as (
    select
        organization_id::string as organization_id,
        null as profile_id,
        null as contract_oid,
        null as product_id,
        'organization' as product_level,
        'deel_hr' as product_category,
        'deel_hr' as product_type,
        'ongoing' as service_type,
        deel_hr_enabled as is_active,
        null as activated_at,
        null as deactivated_at,
        null as was_migrated,
        null as migrated_at,
        null as migrated_to
    from {{ ref('dim_organization') }}
    where deel_hr_enabled = true

),

we_work as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_oid,
        wework.coworking_accesses_id::string as product_id,
        'contract' as product_level,
        'contract_add_on' as product_category,
        'we_work' as product_type,
        'ongoing' as service_type,
        coalesce(wework.cancelled_at is null, false) as is_active,
        wework.activated_at::timestamp_ntz as activated_at,
        wework.cancelled_at::timestamp_ntz as deactivated_at,
        null as was_migrated,
        null as migrated_at,
        null as migrated_to
    from {{ ref('stg_deel_public__coworking_accesses') }} as wework
        left join {{ ref('stg_deel_public__contract') }} as contract
            on wework.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where
        wework.activated_at is not null
        and wework.vendor_type = 'WEWORK'
),

ndas as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_oid,
        fact_ndas.nda_id::string as product_id,
        'contract' as product_level,
        'contract_add_on' as product_category,
        'nda' as product_type,
        'one_off' as service_type,
        null as is_active,
        fact_ndas.created_at::timestamp_ntz as activated_at,
        null as deactivated_at,
        null as was_migrated,
        null as migrated_at,
        null as migrated_to
    from
        {{ ref('fact_ndas') }} as fact_ndas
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
        contract.contract_oid,
        fact_hofy.hofy_equipment_id::string as product_id,
        'contract' as product_level,
        'contract_add_on' as product_category,
        'hofy' as product_type,
        'ongoing' as service_type,
        null as is_active,
        fact_hofy.created_at::timestamp_ntz as activated_at,
        null as deactivated_at,
        null as was_migrated,
        null as migrated_at,
        null as migrated_to
    from
        {{ ref('hofy_equipments') }} as fact_hofy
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
        fact_bc.contract_oid,
        fact_bc.background_check_id::string as product_id,
        'contract' as product_level,
        'contract_add_on' as product_category,
        'background_check' as product_type,
        'one_off' as service_type,
        null as is_active,
        fact_bc.created_at::timestamp_ntz as activated_at,
        null as deactivated_at,
        null as was_migrated,
        null as migrated_at,
        null as migrated_to
    from
        {{ ref('fact_background_checks') }} as fact_bc
        left join {{ ref('stg_deel_public__contract') }} as contract
            on fact_bc.contract_id = contract.contract_id
    where fact_bc.contract_id is not null
),

mobility_via as (
    select
        organization_id::string as organization_id,
        applicant_profile_id::string as profile_id,
        contract_oid,
        id::string as product_id,
        'contract' as product_level,
        'contract_add_on' as product_category,
        'mobility_visa_immigration_assessment' as product_type,
        'one_off' as service_type,
        null as is_active,
        created_at::timestamp_ntz as activated_at,
        null as deactivated_at,
        null as was_migrated,
        null as migrated_at,
        null as migrated_to
    from {{ ref('deel_mobility_visa_immigration_assessments') }}
    where contract_oid is not null
),

mobility_wav as (
    select
        organization_id::string as organization_id,
        applicant_profile_id::string as profile_id,
        contract_oid,
        id::string as product_id,
        'contract' as product_level,
        'contract_add_on' as product_category,
        'mobility_work_authorization_verification' as product_type,
        'one_off' as service_type,
        null as is_active,
        created_at::timestamp_ntz as activated_at,
        null as deactivated_at,
        null as was_migrated,
        null as migrated_at,
        null as migrated_to
    from {{ ref('deel_mobility_work_authorization_verifications') }}
    where contract_oid is not null
),

mobility_visa_apps as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        visas.contract_oid,
        visas.visa_application_id::string as product_id,
        'contract' as product_level,
        'contract_add_on' as product_category,
        'mobility_visa_applications' as product_type,
        'one_off' as service_type,
        null as is_active,
        visas.created_at::timestamp_ntz as activated_at,
        null as deactivated_at,
        null as was_migrated,
        null as migrated_at,
        null as migrated_to
    from
        {{ ref('deel_mobility_visa_applications') }} as visas
        left join {{ ref('stg_deel_public__contract') }} as contract
            on visas.contract_oid = contract.contract_oid
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where visas.contract_id is not null
),

benefits as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_oid,
        benefits.ba_contract_benefit_id::string as product_id,
        'contract' as product_level,
        'contract_add_on' as product_category,
        'benefits' as product_type,
        'ongoing' as service_type,
        coalesce(benefits.end_at is null or benefits.end_at > current_date, false) as is_active,
        benefits.start_at::timestamp_ntz as activated_at,
        benefits.end_at::timestamp_ntz as deactivated_at,
        null as was_migrated,
        null as migrated_at,
        null as migrated_to
    from
        {{ ref('fact_ba_benefits') }} as benefits
        left join {{ ref('stg_deel_public__contract') }} as contract
            on benefits.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where benefits.contract_id is not null
),

integrations as (
    select
        organization_id::string as organization_id,
        null as profile_id,
        null as contract_oid,
        integration_id::string as product_id,
        'organization' as product_level,
        'integration' as product_category,
        concat('integration', '_', lower(integration_name)) as product_type,
        'ongoing' as service_type,
        null as is_active,
        integration_activated_at::timestamp_ntz as activated_at,
        null as deactivated_at,
        null as was_migrated,
        null as migrated_at,
        null as migrated_to
    from
        {{ ref('fact_integrations') }}
    where
        organization_id is not null
        and integration_built_by = 'deel'
),

api_usage_base as (
    select
        organization_id::string as organization_id,
        min(activity_month) as first_month,
        max(activity_month) as last_month,
        coalesce(last_month = date_trunc(month, current_date), false) as is_active
    from {{ ref('fact_api_org_monthly_activity') }}
    group by 1
),

api as (
    select
        organization_id::string as organization_id,
        null as profile_id,
        null as contract_oid,
        organization_id::string as product_id,
        'organization' as product_level,
        'api' as product_category,
        'api' as product_type,
        'ongoing' as service_type,
        is_active,
        first_month::timestamp_ntz as activated_at,
        iff(is_active = false, last_month, null) as deactivated_at,
        null as was_migrated,
        null as migrated_at,
        null as migrated_to
    from api_usage_base
    where organization_id is not null
),

shield as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_oid,
        shield.shield_agreement_datum_id::string as product_id,
        'contract' as product_level,
        'contract_add_on' as product_category,
        'shield' as product_type,
        'ongoing' as service_type,
        coalesce(shield.ended_at is null, false) as is_active,
        shield.activated_at::timestamp_ntz as activated_at,
        shield.ended_at::timestamp_ntz as deactivated_at,
        null as was_migrated,
        null as migrated_at,
        null as migrated_to
    from
        {{ ref('int_shield_contracts') }} as shield
        left join {{ ref('stg_deel_public__contract') }} as contract
            on shield.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where shield.contract_id is not null
),

cards as (
    select
        profile.last_organization_id::string as organization_id,
        cards.contractor_id::string as profile_id,
        null as contract_oid,
        cards.card_user_id::string as product_id,
        'contract' as product_level,
        'payments_add_on' as product_category,
        'deel_card' as product_type,
        'ongoing' as service_type,
        cards.is_active,
        cards.created_at::timestamp_ntz as activated_at,
        null as deactivated_at,
        null as was_migrated,
        null as migrated_at,
        null as migrated_to
    from
        {{ ref('dim_card_user') }} as cards
        left join {{ ref('stg_deel_public__profile') }} as profile
            on cards.contractor_id = profile.profile_id
    where cards.contractor_id is not null
),

advances as (
    select
        legal_ent.organization_id::string as organization_id,
        contract.contractor_profile_id::string as profile_id,
        contract.contract_oid,
        advance.advance_id::string as product_id,
        'contract' as product_level,
        'payments_add_on' as product_category,
        'deel_advance' as product_type,
        'one-off' as service_type,
        null as is_active,
        advance.approved_at::timestamp_ntz as activated_at,
        null as deactivated_at,
        null as was_migrated,
        null as migrated_at,
        null as migrated_to
    from
        {{ ref('fact_advances') }} as advance
        left join {{ ref('stg_deel_public__contract') }} as contract
            on advance.contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__legal_entities') }} as legal_ent
            on contract.client_legal_entity_id = legal_ent.legal_entity_id
    where
        advance.contractor_id is not null
        and advance.approved_at is not null
),

union_t as (
    select *
    from contracts

    union all

    select *
    from deel_hr

    union all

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
    from mobility_via

    union all

    select *
    from mobility_wav

    union all

    select *
    from mobility_visa_apps

    union all

    select *
    from benefits

    union all

    select *
    from integrations

    union all

    select *
    from api

    union all

    select *
    from shield

    union all

    select *
    from cards

    union all

    select *
    from advances
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'product_id']) }} as unique_key,
        *
    from union_t
)

select *
from final
