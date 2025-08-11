-- stg_deel_it_public__hardware_policies

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        name,
        organization_id,
        allowance_amount,
        allowance_currency,
        over_budget_action,
        within_budget_action,
        allowance_products_count,
        auto_approve_first_laptop,
        team_member_create_order_enabled,
        override_company_default_contract_settings
    from {{ source('deelit_public_stream', 'hardware_policies') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
