-- snowflake_contracts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with final as (
    select
        contract_number,
        contract_start_date,
        contract_end_date,
        is_currently_active,
        contract_commitment
    from {{ ref('int_snowflake_contracts') }}
)

select *
from final
