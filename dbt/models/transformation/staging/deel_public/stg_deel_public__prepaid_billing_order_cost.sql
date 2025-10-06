-- stg_deel_public__prepaid_billing_order_cost.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as prepaid_billing_order_cost_id,
        prepaid_billing_client_contract_id,

        -- Numerics
        cost_amount_eor,
        cost_amount_contractor,
        cost_amount_shield,
        cost_amount_peo,
        cost_amount_us_payroll,
        cost_amount_global_payroll,
        cost_amount_premium,
        cost_amount_other,

        -- Timestamps
        created_at::timestamp_tz as created_at

    from {{ source('deel_public', 'prepaid_billing_order_cost') }}
    where not _fivetran_deleted
)

select *
from final
