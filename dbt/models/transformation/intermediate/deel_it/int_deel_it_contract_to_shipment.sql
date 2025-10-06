-- int_deel_it_contract_to_shipment

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        contract_id,
        first_shipment_id
    from {{ ref('int_deel_it_rental_contracts') }}
    where is_main = true

    union all

    select
        contract_id,
        delivery_shipment_id as first_shipment_id
    from {{ ref('int_deel_it_purchase_contracts') }}

)

select * from final
