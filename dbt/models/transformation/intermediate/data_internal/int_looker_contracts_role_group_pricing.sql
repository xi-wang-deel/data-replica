-- int_looker_contracts_role_group_pricing.sql

{{
  config(
    materialized = 'view',
    schema = 'data_internal',
    tags = ['daily', 'data_internal']
  )
}}

with final as (
    select
        lcrgp.looker_contract_id,
        lcrgp.role_group_pricing_id,
        lcrgp.role_group,
        lcrgp.commitment_amount as user_count_commitment,
        lcrgp.commitment_unit_price as price_per_user_usd,
        lcrgp.commitment_total_price as total_commitment_usd,
        lc.is_currently_active as is_currently_active
    from {{ ref('looker_contract_role_group_pricing') }} as lcrgp
        inner join {{ ref('int_looker_contracts') }} as lc on lcrgp.looker_contract_id = lc.looker_contract_id
)

select *
from final
