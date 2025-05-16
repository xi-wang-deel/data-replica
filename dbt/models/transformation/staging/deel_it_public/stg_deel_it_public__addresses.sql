-- stg_deel_it_public__addresses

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
        state,
        country
    from {{ source('deelit_public_stream', 'addresses') }}

)

select * from final
