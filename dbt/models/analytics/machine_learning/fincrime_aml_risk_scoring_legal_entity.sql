-- fincrime_aml_risk_scoring_legal_entity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['daily']
) }}

-- Define the Weights of the scores
{% set weight_legal_entity_registration_country_risk = 2 %}
{% set weight_legal_entity_operation_country_risk = 2 %}
{% set weight_recently_incrorporated = 1 %}
{% set weight_ubo_citizenship_country = 2 %}
{% set weight_active_products = 5 %}
{% set weight_adverse_media = 2 %}
{% set weight_active_monitoring = 2 %}
{% set weight_client_payments_per_contract = 2 %}
{% set weight_high_risk_industry = 2 %}

-- Define the scoring column names
{%
    set organization =
    [
        "score_ubo_citizenship_country",
        "score_active_products",
        "score_adverse_media",
        "score_active_monitoring",
        "score_high_risk_industry"
    ]
%}

{%
    set legal_entity =
    [
        "score_legal_entity_registration_country_risk",
        "score_legal_entity_operation_country_risk",
        "score_recently_incrorporated"
    ]
%}

{%
    set client =
    [
        "score_client_payments_per_contract"
    ]
%}

{%
    set scoring_columns =
            organization +
            legal_entity +
            client
%}

{% set columns_string = scoring_columns | join(', ') %}

{% set columns_sum = scoring_columns | join(' + ') %}

with signals as (
    select
        organization_id,
        legal_entity_id,
        -- weight * score
        {{ weight_legal_entity_registration_country_risk }} * (case when legal_entity_registration_country_risk = 0 then 0 else 2 * legal_entity_registration_country_risk - 1 end) as score_legal_entity_registration_country_risk, -- transform 0,1,2,3 to 0,1,3,5
        {{ weight_legal_entity_operation_country_risk }} * (case when legal_entity_operation_country_risk = 0 then 0 else 2 * legal_entity_operation_country_risk - 1 end) as score_legal_entity_operation_country_risk, -- transform 0,1,2,3 to 0,1,3,5
        {{ weight_recently_incrorporated }} * (case when is_recently_incrorporated = true then 5 else 1 end) as score_recently_incrorporated,
        {{ weight_ubo_citizenship_country }} * (case when max_ubo_citizenship_country_level = 0 then 0 else 2 * max_ubo_citizenship_country_level - 1 end) as score_ubo_citizenship_country, -- transform 0,1,2,3 to 0,1,3,5
        {{ weight_active_products }} * greatest(gp_active, ic_active, eor_active, peo_active) as score_active_products,
        {{ weight_adverse_media }} * (case when had_adverse_media_last_month = true then 5 else 1 end) as score_adverse_media,
        {{ weight_active_monitoring }} * (case when number_of_monitor_flags > 0 then 5 else 1 end) as score_active_monitoring,
        {{ weight_client_payments_per_contract }}
        * (case when max_client_payments_per_contract_ratio > 0 then 5 else 1 end) as score_client_payments_per_contract,
        {{ weight_high_risk_industry }} * (case when high_risk_industry = true then 5 else 1 end) as score_high_risk_industry
    from
        {{ ref('aml_legal_entity_risk_scoring_features') }}
)

-- All information to be present in table - represents the risk scoring
select
    -- Information
    legal_entity_id,
    organization_id,
    {{ columns_string }},
    {{ normalized_sum_of_columns(organization, 'organization_normalized_risk_score') }},
    {{ normalized_sum_of_columns(legal_entity, 'legal_entity_normalized_risk_score') }},
    {{ normalized_sum_of_columns(client, 'client_normalized_risk_score') }},
    {{ normalized_sum_of_columns(scoring_columns, 'normalized_risk_score') }},
    {{ columns_sum }} as risk_score
from
    signals
