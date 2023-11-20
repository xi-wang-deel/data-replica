-- equities_with_contracts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_extra',
    tags = ['daily'],
) }}

with final as (
    select
        -- IDs
        equity_id,
        hris_profile_id,
        organization_id,
        contract_id,
        contract_oid,

        -- Strings
        contract_type_group,
        contract_type_main,

        -- Booleans
        is_contract_active,
        is_shielded

    from {{ ref('int_equities_with_contracts') }}
)

select *
from final
