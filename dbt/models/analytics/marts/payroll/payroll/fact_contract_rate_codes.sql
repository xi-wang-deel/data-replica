-- fact_contract_rate_codes.sql
{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'contract_rate_code_id',
    schema = 'payroll',
    tags = ['daily']
) }}

with final as (

    select
    -- IDs
        contract_rate_code_id,
        contract_id,
        organization_id,
        legal_entity_id,
        rate_code_id,

        -- Strings
        code,
        rate_code_label,

        -- Numerics
        rate,

        -- Booleans
        is_contract_rate_code_active,
        is_contract_rate_code_primary,

        -- Timestamps
        contract_rate_created_at,
        contract_rate_effective_date,
        rate_code_created_at

    from {{ ref('int_contract_rate_codes') }}
)

select *
from final
