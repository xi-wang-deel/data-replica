-- aml_legal_entity_risk_scoring_features.sql

{{ config(
    materialized = 'table',
    schema = 'machine_learning',
    tags = ['daily']
) }}


with country_risk_mapping as (
    select
        iso_country_code as country_code,
        risk_value
    from
        {{ ref('aml_country_risk') }}
),

high_risk_industries as (
    select
        leg.id as legal_entity_id,
        true as high_risk_industry,
        leg.sic_number as sic_code
    from
        {{ ref('aml_industry_risk') }} as ris
        inner join
            {{ source('deel_public', 'legalentities') }} as leg
            on ris.sic_code = leg.sic_number
),

ubo_info as (
    select
        cddcore.cdd_core_id,
        max(case
            when array_contains('owner', cddusers.responsibilities::array (varchar))
                then country_risk.risk_value
            else 0
        end) as max_owner_risk,
        max(case
            when array_contains('controllingOfficer', cddusers.responsibilities::array (varchar))
                then country_risk.risk_value
            else 0
        end) as max_controlling_officer_risk
    from
        {{ ref('stg_deel_cdd__cdd_users') }} as cddusers
        left join
            {{ ref('stg_deel_cdd__cdd_core') }} as cddcore
            on cddusers.cdd_core_id = cddcore.cdd_core_id
        left join
            {{ ref('aml_country_risk') }} as country_risk
            on cddusers.citizenship = country_risk.iso_country_code
    group by cddcore.cdd_core_id
),

-- adverse_media as (
--     select
--         scr.entity_id as organization_id,
--         true as had_adverse_media_last_month
--     from
--         {{ ref('stg_deel_public__screenings') }} as scr
--     where
--         scr.entity_type = 'Organization'
--         and scr.type = 'ADVERSE_MEDIA'
--         and length(scr.response) > 4
--         and scr.updated_at >= dateadd(month, -1, current_date())
-- ),

-- profile_level_info as (
--     select
--         map.organization_id,
--         case when tag.tag_name = 'tm-monitor' then 1 else 0 end as has_tm_monitor_flag,
--         case when note.note_text ilike '%fraud%' then 1 else 0 end as has_fraud_in_notes,
--         div0null(clf.average_monthly_successful_payments, clf.total_number_of_contracts) as payments_per_contract_ratio
--     from
--         {{ ref('base_profile_organization_mapping') }} as map
--         left join {{ ref('product_admin_tags') }} as tag
--             on map.profile_id = tag.profile_id
--         left join {{ ref('stg_deel_admin__profile_notes') }} as note
--             on map.profile_id = note.profile_id
--         left join {{ ref('fincrime_risk_scoring_client_features') }} as clf
--             on map.profile_id = clf.profile_id
-- ),

-- organization_profiles_info as (
--     select
--         organization_id,
--         sum(has_tm_monitor_flag) as number_of_monitor_flags,
--         sum(has_fraud_in_notes) as number_of_fraud_in_notes,
--         max(payments_per_contract_ratio) as max_client_payments_per_contract_ratio
--     from
--         profile_level_info
--     group by
--         organization_id
-- ),

active_products as (
    select
        legal_entity_id,
        products,
        case
            when array_contains('GP_PAYMENTS', products::array (varchar)) then 1
            else 0
        end as gp_active,
        case
            when array_contains('eor', products::array (varchar)) then 1
            else 0
        end as eor_active,
        case
            when array_contains('peo', products::array (varchar)) then 1
            else 0
        end as peo_active,
        case
            when array_contains('usp', products::array (varchar)) then 1
            else 0
        end as usp_active,
        case
            when array_contains('ic', products::array (varchar)) then 3
            else 0
        end as ic_active
    from {{ ref('stg_deel_cdd__legal_entity_onboarding_info') }}
)

select
    corele.cdd_core_id,
    lee.legal_entity_id,
    lee.organization_id,
    -- Countries
    lee.country_code as legal_entity_registration_country_code,
    coalesce(regco.risk_value, 0) as legal_entity_registration_country_risk,
    lee.postal_address_country as legal_entity_operation_country_code,
    coalesce(hqco.risk_value, 0) as legal_entity_operation_country_risk,
    -- Entity age
    supp.formation_date,
    lee.created_at as legal_entity_account_creation,
    case
        when supp.formation_date is not null then datediff('year', supp.formation_date, current_date())
    end as entity_age,
    -- UBO AND CO
    ubo.max_owner_risk,
    ubo.max_controlling_officer_risk,
    -- Products used
    coalesce(prod.gp_active, 0) as gp_active, -- LOW
    coalesce(prod.eor_active, 0) as eor_active, -- LOW
    coalesce(prod.peo_active, 0) as peo_active, -- LOW
    coalesce(prod.usp_active, 0) as usp_active, -- LOW
    coalesce(prod.ic_active * 3, 0) as ic_active, -- MED
    -- Adverse media
    -- coalesce(ame.had_adverse_media_last_month, false) as had_adverse_media_last_month,
    -- Organization profile level info
    -- coalesce(opi.number_of_monitor_flags, 0) as number_of_monitor_flags,
    -- coalesce(opi.number_of_fraud_in_notes, 0) as number_of_fraud_in_notes,
    -- coalesce(opi.max_client_payments_per_contract_ratio, 0) as max_client_payments_per_contract_ratio,
    -- Industry
    coalesce(hri.high_risk_industry, false) as high_risk_industry,
    hri.sic_code,
    lee.industry as industry
from
    {{ ref('stg_deel_cdd__cdd_core') }} as corele
    left join {{ ref('stg_deel_cdd__cdd_supplementals') }} as supp
        on corele.cdd_core_id = supp.cdd_core_id
    left join {{ ref('int_legal_entity') }} as lee
        on corele.legal_entity_id = lee.legal_entity_id
    left join active_products as prod
        on lee.legal_entity_id = prod.legal_entity_id
    left join ubo_info as ubo
        on corele.cdd_core_id = ubo.cdd_core_id
    -- left join adverse_media as ame
    --     on lee.organization_id = ame.organization_id
    -- left join organization_profiles_info as opi
    --     on lee.organization_id = opi.organization_id
    left join high_risk_industries as hri
        on lee.legal_entity_id = hri.legal_entity_id
    left join country_risk_mapping as hqco
        on lee.postal_address_country = hqco.country_code
    left join country_risk_mapping as regco
        on lee.country_code = regco.country_code
