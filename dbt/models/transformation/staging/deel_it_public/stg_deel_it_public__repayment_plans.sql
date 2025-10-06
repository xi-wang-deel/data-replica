-- stg_deel_it_public__repayment_plans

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
        two_id,
        status,
        hofy_subsidiary_id,
        billing_entity_id,
        funding_checked_at,
        number_of_periods,
        initial_amount_amount as initial_amount,
        initial_amount_currency,
        final_amount_amount as final_amount,
        final_amount_currency,
        is_one_off,
        cancelled_amount_amount as cancelled_amount,
        cancelled_amount_currency,
        cancel_on,
        fulfilled_on,
        type,
        deleted_at
    from {{ source('deelit_public_stream', 'repayment_plans') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select *
from final
