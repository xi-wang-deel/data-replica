-- fincrime_aml_risk_scoring_legal_entity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['daily']
) }}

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

with signals as (
    select
        organization_id,
        legal_entity_id,
        legal_entity_registration_country_risk as score_legal_entity_registration_country_risk,
        legal_entity_operation_country_risk as score_legal_entity_operation_country_risk,
        case when is_recently_incrorporated = true then 1 else 0 end as score_recently_incrorporated,
        max_ubo_citizenship_country_level as score_ubo_citizenship_country,
        gp_active + ic_active + eor_active + peo_active as score_active_products,
        case when had_adverse_media_last_month = true then 1 else 0 end as score_adverse_media,
        number_of_monitor_flags as score_active_monitoring,
        max_client_payments_per_contract_ratio as score_client_payments_per_contract,
        case when high_risk_industry = true then 3 else 0 end as score_high_risk_industry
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
    {{ normalized_sum_of_columns(scoring_columns, 'normalized_risk_score') }}
from
    signals
