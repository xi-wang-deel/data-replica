-- finance_contracts

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        contract_id,
        contract_oid,
        eor_contract_id,
        team_id,
        worker_profile_id,
        client_profile_id,
        client_legal_entity_id,
        -- Strings
        contract_type,
        contract_type_main,
        contract_aggregation,
        status,
        eor_type,
        -- Booleans
        is_contract_ic,
        is_contract_deleted,
        is_active_now,
        -- Timestamps
        created_at,
        activated_at,
        eor_contracts_exclusivity_end
    from {{ ref('int_finance_contracts') }}
)

select *
from final
