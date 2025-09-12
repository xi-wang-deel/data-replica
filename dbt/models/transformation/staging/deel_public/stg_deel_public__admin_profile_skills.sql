-- stg_deel_public__admin_profile_skills.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id as admin_profile_skill_id,
        admin_profile_id,
        skill_id,
        skill_option_id,

        -- Strings
        -- Booleans

        -- Timestamps
        created_at::timestamp_tz as profile_skill_created_at,
        updated_at::timestamp_tz as profile_skill_updated_at,
        flow_published_at::timestamp_tz as fivetran_synced_at

    from {{ source('deel_public_stream', 'admin_profile_skills') }}
    where "_meta/op" != 'd'

)

select *
from final
