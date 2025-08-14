-- stg_deel_it_public__organization_term_and_conditions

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
        term_and_condition_id,
        created_at,
        updated_at,
        start_on

    from {{ source('deelit_public_stream', 'organization_term_and_conditions') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
