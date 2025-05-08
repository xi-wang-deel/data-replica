-- fincrime_aml_risk_scoring_legal_entity_all.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['daily']
) }}

-- Define the Weights of the scores
{% set weight_registration_country = 0.20 %}
{% set weight_operation_country = 0.20 %}
{% set weight_industry = 0.25 %}
{% set weight_recently_incorporated = 0.15 %}
{% set weight_adverse_media = 0.20 %}


-- Define the scoring column names
{%
    set scoring_columns =
    [
        "score_registration_country",
        "score_operation_country",
        "score_industry",
        "score_recently_incorporated",
        "score_adverse_media"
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
        -- weight * score
        ({{ weight_registration_country }} * (case when legal_entity_registration_country_risk = 0 then 1 else 2 * legal_entity_registration_country_risk - 1 end)) as score_registration_country, -- transform 0,1,2,3 to 1,1,3,5
        ({{ weight_operation_country }} * (case when legal_entity_operation_country_risk = 0 then 1 else 2 * legal_entity_operation_country_risk - 1 end)) as score_operation_country, -- transform 0,1,2,3 to 1,1,3,5
        ({{ weight_industry }} * (case when high_risk_industry = true then 5 else 1 end)) as score_industry,
        ({{ weight_recently_incorporated }} * (case when is_recently_incorporated = true then 5 else 1 end)) as score_recently_incorporated,
        ({{ weight_adverse_media }} * (case when number_of_adverse_media > 0 then 5 else 1 end)) as score_adverse_media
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
    {{ columns_string }},
    {{ normalized_sum_of_columns(scoring_columns, 'normalized_risk_score') }},
    {{ columns_sum }} as risk_score
from
    signals
