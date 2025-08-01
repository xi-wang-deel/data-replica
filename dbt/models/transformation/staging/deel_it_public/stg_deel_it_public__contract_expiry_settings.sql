-- stg_deel_it_public__contract_expiry_settings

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
        payment_schema,
        organization_id,
        contract_end_option,
        contract_extend_option,
        parent_product_category_group
    from {{ source('deelit_public_stream', 'contract_expiry_settings') }}
    --Remove deleted rows
    where "_meta/op" != 'd'
)

select *
from final
