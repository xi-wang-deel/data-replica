-- stg_deel_it_public__dse_assessment_results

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
        submitted_at,
        cast(submitted_at as date) as submitted_date,
        user_id
    from {{ source('deelit_public_stream', 'dse_assessment_results') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
