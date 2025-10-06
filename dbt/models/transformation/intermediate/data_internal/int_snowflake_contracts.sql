-- int_snowflake_contracts.sql

{{
  config(
    materialized = 'view',
    schema = 'data_internal',
    tags = ['daily', 'data_internal']
  )
}}

with final as (
    select
        contract_number,
        min(start_date) as contract_start_date,
        max(coalesce(expiration_date, end_date)) as contract_end_date,
        datediff('day', contract_start_date, contract_end_date) as contract_days,
        datediff('year', contract_start_date, contract_end_date) as contract_years,
        coalesce(current_date between contract_start_date and contract_end_date, false) as is_currently_active,
        sum(amount) as contract_commitment
    from {{ ref('stg_snowflake_public_deel__contract_items') }}
    group by contract_number
)

select *
from final
