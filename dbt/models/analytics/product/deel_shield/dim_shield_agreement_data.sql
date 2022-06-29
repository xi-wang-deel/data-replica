{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

select
    shield_agreement_id,
    msa_contract_id,
    agreement_id,
    provider_id,
    provider_organization_id,
    provider_legal_entity_id,
    client_organization_id,
    client_legal_entity_id,
    created_at,
    updated_at
from
    {{ active_snapshot('shield_agreement_snapshot') }}
