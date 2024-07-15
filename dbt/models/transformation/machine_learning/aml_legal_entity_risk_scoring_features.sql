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
        true as high_risk_industry
    from
        {{ ref('aml_industry_risk') }} as ris
        inner join
            {{ source('deel_public', 'legalentities') }} as leg
            on ris.sic_code = leg.sic_number
),

recently_incorporated as (
    select distinct -- fact_cdd2_checks has duplicates
        scr.legal_entity_id, -- not always present
        scr.organization_id, -- use this if legal_entity not present
        true as is_recently_incrorporated,
        scr.status
    from
        {{ source('deel_public', 'cdd2screenings') }} as scr
        left join
            {{ ref('fact_cdd2_checks') }} as chk
            on scr.id = chk.screening_id
    where
        chk.check_type = 'RECENTLY_INCORPORATED'
),

ubo_info as (
    select
        org.organization_id,
        max(crm.risk_value) as max_ubo_citizenship_country_level
        -- shr.identity_profile_id as ubo_profile_id,
        -- shr.percentage as percentage_share,
        -- prof.citizen_country as ubo_citizenship_country_code
    from {{ ref('stg_deel_public__shareholders') }} as shr
        left join {{ ref('dim_profile') }} as prof
            on shr.identity_profile_id = prof.profile_id
        left join {{ ref('dim_organization') }} as org
            on prof.last_organization_id = org.organization_id
        left join country_risk_mapping as crm
            on prof.citizen_country = crm.country_code
    where shr.identity_profile_id is not null and org.organization_id is not null and prof.citizen_country is not null
    group by org.organization_id
),

adverse_media as (
    select
        scr.entity_id as organization_id,
        true as had_adverse_media_last_month
    from
        {{ ref('stg_deel_public__screenings') }} as scr
    where
        scr.entity_type = 'Organization'
        and scr.type = 'ADVERSE_MEDIA'
        and length(scr.response) > 4
        and scr.updated_at >= dateadd(month, -1, current_date())
),

profile_level_info as (
    select
        map.organization_id,
        case when tag.tag_name = 'tm-monitor' then 1 else 0 end as has_tm_monitor_flag,
        case when note.note_text ilike '%fraud%' then 1 else 0 end as has_fraud_in_notes,
        div0null(clf.average_monthly_successful_payments, clf.total_number_of_contracts) as payments_per_contract_ratio
    from
        {{ ref('base_profile_organization_mapping') }} as map
        left join {{ ref('product_admin_tags') }} as tag
            on map.profile_id = tag.profile_id
        left join {{ ref('stg_deel_admin__profile_notes') }} as note
            on map.profile_id = note.profile_id
        left join {{ ref('fincrime_risk_scoring_client_features') }} as clf
            on map.profile_id = clf.profile_id
),

organization_profiles_info as (
    select
        organization_id,
        sum(has_tm_monitor_flag) as number_of_monitor_flags,
        sum(has_fraud_in_notes) as number_of_fraud_in_notes,
        max(payments_per_contract_ratio) as max_client_payments_per_contract_ratio
    from
        profile_level_info
    group by
        organization_id
)

select
    lee.legal_entity_id,
    lee.organization_id,
    lee.country_code as legal_entity_registration_country_code,
    greatest(coalesce(hqco.risk_value, 0), coalesce(regco.risk_value, 0)) as legal_entity_registration_country_risk,
    lee.country_code as legal_entity_operation_country_code, -- to be added
    greatest(coalesce(hqco.risk_value, 0), coalesce(regco.risk_value, 0)) as legal_entity_operation_country_risk, -- to be added
    lee.created_at as legal_entity_account_creation,
    orgf.industry,
    coalesce(rinc.is_recently_incrorporated, false) as is_recently_incrorporated,
    coalesce(ubo.max_ubo_citizenship_country_level, 0) as max_ubo_citizenship_country_level,
    coalesce(prod.gp_active, 0) as gp_active, -- LOW
    coalesce(prod.eor_active, 0) as eor_active, -- LOW
    coalesce(prod.peo_active, 0) as peo_active, -- LOW
    coalesce(prod.ic_active * 3, 0) as ic_active, -- MED
    coalesce(ame.had_adverse_media_last_month, false) as had_adverse_media_last_month,
    coalesce(opi.number_of_monitor_flags, 0) as number_of_monitor_flags,
    coalesce(opi.number_of_fraud_in_notes, 0) as number_of_fraud_in_notes,
    coalesce(opi.max_client_payments_per_contract_ratio, 0) as max_client_payments_per_contract_ratio,
    coalesce(hri.high_risk_industry, false) as high_risk_industry
from
    {{ ref('dim_legal_entity') }} as lee
    left join {{ ref('fincrime_organization_risk_scoring_features') }} as orgf
        on lee.organization_id = orgf.organization_id
    left join {{ ref('rpt_organization_product_recommendations') }} as prod
        on lee.organization_id = prod.organization_id
    left join recently_incorporated as rinc
        on
            (rinc.legal_entity_id is not null and lee.legal_entity_id = rinc.legal_entity_id)
            or (rinc.legal_entity_id is null and lee.organization_id = rinc.organization_id)
    left join ubo_info as ubo
        on lee.organization_id = ubo.organization_id
    left join adverse_media as ame
        on lee.organization_id = ame.organization_id
    left join organization_profiles_info as opi
        on lee.organization_id = opi.organization_id
    left join high_risk_industries as hri
        on lee.legal_entity_id = hri.legal_entity_id
    left join country_risk_mapping as hqco
        on orgf.headquarters_country = hqco.country_code
    left join country_risk_mapping as regco
        on lee.country_code = regco.country_code
