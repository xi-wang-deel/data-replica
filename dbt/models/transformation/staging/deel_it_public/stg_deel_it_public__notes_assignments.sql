-- stg_deel_it_public__notes_assignments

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
        note_id,
        assignment_id

    from {{ source('deelit_public_stream', 'notes_assignments') }}

)

select *
from final
