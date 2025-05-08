-- aml_legal_entity_risk_scoring_features_all.sql

{{ config(
    materialized = 'table',
    schema = 'machine_learning',
    tags = ['daily']
) }}


with country_risk_mapping as (
    select
        iso_country_code as country_code,
        try_to_number(risk_value::string) as risk_value -- Ensures empty strings become NULL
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
            on ris.sic_code = try_to_number(leg.sic_number::string) -- Applied try_to_number to leg.sic_number
),

recently_incorporated as (
    select distinct -- fact_cdd2_checks has duplicates
        scr.legal_entity_id, -- not always present
        scr.organization_id, -- use this if legal_entity not present
        true as is_recently_incorporated,
        scr.status
    from
        {{ source('deel_public', 'cdd2screenings') }} as scr
        left join
            {{ ref('fact_cdd2_checks') }} as chk
            on scr.id = chk.screening_id
    where
        chk.check_type = 'RECENTLY_INCORPORATED'
),

adverse_media as (
    select
        scr.entity_id as legal_entity_id,
        count(*) as number_of_adverse_media
    from
        {{ ref('stg_deel_public__screenings') }} as scr
    where
        scr.entity_type = 'LegalEntity'
        and scr.type = 'ADVERSE_MEDIA'
    group by scr.entity_id
)

select
    lee.legal_entity_id,
    lee.legal_entity_name,
    lee.organization_id,
    org.legal_company_name,
    regco.country_code as legal_entity_registration_country_code,
    coalesce(regco.risk_value, 0) as legal_entity_registration_country_risk,
    hqco.country_code as legal_entity_operation_country_code,
    coalesce(hqco.risk_value, 0) as legal_entity_operation_country_risk,
    lee.created_at as legal_entity_account_creation,
    coalesce(rinc.is_recently_incorporated, false) as is_recently_incorporated,
    lee.industry as legal_entity_industry,
    coalesce(hri.high_risk_industry, false) as high_risk_industry,
    org.industry as organization_industry,
    ame.number_of_adverse_media
from
    {{ ref('int_legal_entity') }} as lee
    left join {{ ref('base_organization') }} as org
        on lee.organization_id = org.organization_id
    left join recently_incorporated as rinc
        on
            (rinc.legal_entity_id is not null and lee.legal_entity_id = rinc.legal_entity_id)
            or (rinc.legal_entity_id is null and lee.organization_id = rinc.organization_id)
    left join adverse_media as ame
        on lee.legal_entity_id = ame.legal_entity_id
    left join high_risk_industries as hri
        on lee.legal_entity_id = hri.legal_entity_id
    left join country_risk_mapping as hqco
        on org.headquarters_country = hqco.country_code
    left join country_risk_mapping as regco
        on lee.country_code = regco.country_code
