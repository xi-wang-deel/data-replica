-- aml_legal_entity_risk_scoring_features_all.sql

{{ config(
    materialized = 'table',
    schema = 'machine_learning',
    tags = ['daily']
) }}


with country_risk_mapping as (
    select
        iso_country_code as country_code,
        try_to_number(risk_value::string) as risk_value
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
            {{ source('deel_public_stream', 'legalentities') }} as leg
            on ris.sic_code = try_to_number(leg.sic_number::string)
)

select
    lee.legal_entity_id,
    lee.legal_entity_name,
    lee.organization_id,
    org.legal_company_name,
    lee.postal_address_country as legal_entity_registration_country_code,
    coalesce(regco.risk_value, 0) as legal_entity_registration_country_risk,
    opco.country_code as legal_entity_operation_country_code,
    coalesce(opco.risk_value, 0) as legal_entity_operation_country_risk,
    lee.industry as legal_entity_industry,
    coalesce(hri.high_risk_industry, false) as high_risk_industry,
    lee.has_ic as has_active_ic_contract
from
    {{ ref('int_legal_entity') }} as lee
    left join {{ ref('base_organization') }} as org
        on lee.organization_id = org.organization_id
    left join high_risk_industries as hri
        on lee.legal_entity_id = hri.legal_entity_id
    left join country_risk_mapping as regco
        on lee.postal_address_country = regco.country_code
    left join country_risk_mapping as opco
        on lee.country_code = opco.country_code and lee.is_use_address_as_business_address = true
