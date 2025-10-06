-- equities_with_contracts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['daily'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        equity_id,
        hris_profile_id,
        client_profile_id,
        organization_id,
        contract_id,
        contract_oid,

        -- Strings
        contract_type_group,
        contract_type_main,
        status,
        eor_employment_country,


        -- Booleans
        is_contract_active,
        is_shielded,

        -- Timestamps
        effective_date,
        ic_contractor_invited_at,
        ic_client_invited_at,
        activated_at,
        deactivated_at

    from {{ ref('int_equities_with_contracts') }}
)

select *
from final
