-- int_fivetran_contracts.sql

{{
  config(
    materialized = 'view',
    schema = 'data_internal',
    tags = ['daily', 'data_internal']
  )
}}

with final as (
    select
        contract_id,
        contract_start_date,
        contract_end_date,
        previous_contract_balance,
        contract_commitment,
        contract_commitment + previous_contract_balance as remaining_contract_commitment,
        coalesce(current_date between contract_start_date and contract_end_date, false) as is_currently_active
    from {{ ref('fivetran_contracts') }}
)

select *
from final
