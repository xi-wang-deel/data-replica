-- stg_deel_it_public__invoice_references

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
        reference,
        two_api,
        two_spreadsheet
    from {{ source('deelit_public_stream', 'invoice_references') }}
    --Remove deleted rows
    where "_meta/op" != 'd'
)

select *
from final
