-- fincrime_aml_risk_scoring_legal_entity.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['daily']
) }}

-- Define the Weights of the scores
{% set weight_ubo_citizenship_country = 0.1 %}
{% set weight_co_citizenship_country = 0.1 %}
{% set weight_used_products = 0.15 %}
{% set weight_industry = 0.2 %}
{% set weight_registration_country = 0.15 %}
{% set weight_operation_country = 0.15 %}
{% set weight_recently_incrorporated = 0.1 %}

-- Define the scoring column names
{%
    set legal_entity =
    [
        "score_used_products",
        "score_industry",
        "score_registration_country",
        "score_operation_country",
        "score_recently_incrorporated"
    ]
%}

{%
    set staff =
    [
        "score_ubo_citizenship_country",
        "score_co_citizenship_country"
    ]
%}

{%
    set scoring_columns =
            legal_entity +
            staff
%}

{% set columns_string = scoring_columns | join(', ') %}

{% set columns_sum = scoring_columns | join(' + ') %}

with signals as (
    select
        cdd_core_id,
        organization_id,
        legal_entity_id,
        -- weight * score
        ({{ weight_registration_country }} * (case when legal_entity_registration_country_risk = 0 then 1 else 2 * legal_entity_registration_country_risk - 1 end)) as score_registration_country, -- transform 0,1,2,3 to 1,1,3,5
        ({{ weight_operation_country }} * (case when legal_entity_operation_country_risk = 0 then 1 else 2 * legal_entity_operation_country_risk - 1 end)) as score_operation_country, -- transform 0,1,2,3 to 1,1,3,5
        ({{ weight_recently_incrorporated }} * (case when entity_age > 3 then 1 when entity_age between 1 and 3 then 3 else 5 end))
            as score_recently_incrorporated,
        ({{ weight_ubo_citizenship_country }} * (case
            when max_owner_risk is null then 3
            when max_owner_risk = 0 then 1
            else 2 * max_owner_risk - 1
        end)) as score_ubo_citizenship_country, -- transform 0,1,2,3 to 1,1,3,5 and null to 3
        ({{ weight_co_citizenship_country }} * (case
            when max_controlling_officer_risk is null then 3
            when max_controlling_officer_risk = 0 then 1
            else 2 * max_controlling_officer_risk - 1
        end)) as score_co_citizenship_country, -- transform 0,1,2,3 to 1,1,3,5 and null to 3
        ({{ weight_used_products }} * greatest(gp_active, ic_active, eor_active, peo_active, usp_active, 1)) as score_used_products, -- including 1 to avoid 0
        ({{ weight_industry }} * (case when high_risk_industry = true then 5 else 1 end)) as score_industry
    from
        {{ ref('aml_legal_entity_risk_scoring_features') }}
)

-- All information to be present in table - represents the risk scoring
select
    -- Information
    cdd_core_id,
    legal_entity_id,
    organization_id,
    {{ columns_string }},
    {{ normalized_sum_of_columns(scoring_columns, 'normalized_risk_score') }},
    {{ columns_sum }} as risk_score
from
    signals
