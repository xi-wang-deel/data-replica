-- stg_deel_it_public__subscription_options

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- ids
        id as subscription_option_id,
        subscription_id,
        billing_entity_id,
        organization_contract_id,
        created_by,
        updated_by,

        -- booleans
        do_not_renew,

        -- timestamps
        created_at,
        updated_at

    from {{ source('deelit_public_stream', 'subscription_options') }}
    -- Remove deleted rows
    where "_meta/op" != 'd'

)

select * from final
