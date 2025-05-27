-- fincrime_aml_risk_scoring_legal_entity_all.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['daily']
) }}

-- Define the Weights of the scores
{% set weight_registration_country = 0.25 %}
{% set weight_operation_country = 0.25 %}
{% set weight_industry = 0.25 %}
{% set weight_has_active_ic_contract = 0.25 %}


-- Define the scoring column names
{%
    set scoring_columns =
    [
        "score_registration_country",
        "score_operation_country",
        "score_industry",
        "score_has_active_ic_contract"
    ]
%}

{% set columns_string = scoring_columns | join(', ') %}

{% set columns_sum = scoring_columns | join(' + ') %}

with signals as (
    select
        legal_entity_id,
        legal_entity_name,
        organization_id,
        legal_company_name,
        legal_entity_registration_country_code,
        legal_entity_operation_country_code,
        legal_entity_industry,
        has_active_ic_contract,
        -- weight * score
        ({{ weight_registration_country }} * (case when legal_entity_registration_country_risk = 0 then 1 else 2 * legal_entity_registration_country_risk - 1 end)) as score_registration_country, -- transform 0,1,2,3 to 1,1,3,5
        ({{ weight_operation_country }} * (case when legal_entity_operation_country_risk = 0 then 1 else 2 * legal_entity_operation_country_risk - 1 end)) as score_operation_country, -- transform 0,1,2,3 to 1,1,3,5
        ({{ weight_industry }} * (case when high_risk_industry = true then 5 else 1 end)) as score_industry,
        ({{ weight_has_active_ic_contract }} * (case when has_active_ic_contract = true then 5 else 1 end)) as score_has_active_ic_contract
    from
        {{ ref('aml_legal_entity_risk_scoring_features_all') }}
)

-- All information to be present in table - represents the risk scoring
select
    -- Information
    legal_entity_id,
    legal_entity_name,
    organization_id,
    legal_company_name,
    legal_entity_registration_country_code,
    legal_entity_operation_country_code,
    legal_entity_industry,
    has_active_ic_contract,
    {{ columns_string }},
    {{ normalized_sum_of_columns(scoring_columns, 'normalized_risk_score') }},
    {{ columns_sum }} as risk_score
from
    signals
