-- int_looker_contracts.sql

{{
  config(
    materialized = 'view',
    schema = 'data_internal',
    tags = ['daily', 'data_internal']
  )
}}

with final as (
    select
        looker_contract_id,
        contract_start_date,
        contract_end_date,
        user_count_commitment as users_contract_commitment_usd,
        hosting_commitment as hosting_contract_commitment_usd,
        contract_commitment as total_contract_commitment_usd,
        coalesce(current_date between contract_start_date and contract_end_date, false) as is_currently_active
    from {{ ref('looker_contracts') }}
    where enabled = true
)

select *
from final
