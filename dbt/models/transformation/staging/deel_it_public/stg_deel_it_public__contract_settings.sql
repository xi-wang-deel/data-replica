-- stg_deel_it_public__contract_settings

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
        organization_id,
        parent_product_category,
        acquisition_type,
        rental_term,
        payment_schema,
        service_bundle_id,
        service_payment_schema,
        extended_warranty,
        warranty_payment_schema,
        service_duration,
        hardware_policy_id
    from {{ source('deelit_public_stream', 'contract_settings') }}
    --Remove deleted rows
    where "_meta/op" != 'd'
)

select *
from final
