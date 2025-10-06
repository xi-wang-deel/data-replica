-- stg_deel_it_public__contracts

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
        'CON-' || upper(left(id, 8)) as public_id,
        organization_id,
        cast(created_at as timestamp) as created_at,
        cast(created_at as date) as created_date,
        contract_type,
        rental_term,
        main_item_id,
        term_and_condition_id,
        budget_amount,
        budget_currency,
        budget_exchange_rate,
        budget_from_currency,
        rollover_price_amount as rollover_price,
        rollover_price_currency
    from {{ source('deelit_public_stream', 'contracts') }}
    --Remove deleted rows
    where "_meta/op" != 'd'
)

select *
from final
