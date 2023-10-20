--  contract_terminations.sql

{{
  config(
    materialized = 'table',
    unique_key = 'contract_termination_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with final as (
    select
        -- IDs
        contract_termination_id,
        termination_reason_id,
        organization_id,
        initiated_by_profile_id,
        contract_id,

        -- Strings
        contract_type,
        contract_type_group,
        termination_reason,
        termination_type,
        frequency,
        initiated_by_side,
        description,

        -- Numerics

        -- Booleans
        is_addressable,

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data
    from {{ ref('int_contract_terminations') }}
)

select *
from final
