-- stg_deel_it_public__admins

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id as admin_id,
        user_id,

        -- Strings
        email,
        first_name,
        last_name,
        first_name || ' ' || last_name as full_name,
        picture_url,
        roles,

        -- Booleans
        is_offboarded,

        -- Timestamps
        created_at,
        updated_at,
        first_login_at,
        last_login_at,

        -- Semi-structured data
        created_by,
        updated_by
    from {{ source('deelit_public_stream', 'admins') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
