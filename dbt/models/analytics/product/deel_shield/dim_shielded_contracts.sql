{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

select
    contract_id,
    shield_agreement_datum_id,
    is_shield_deposit_required_before_sign,
    created_at,
    updated_at
from {{ active_snapshot('shielded_contracts_snapshot') }}
