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
        created_at as profile_skill_created_at,
        updated_at as profile_skill_updated_at,
        _fivetran_synced as fivetran_synced_at

    from {{ source('deel_public', 'admin_profile_skills') }}
    where _fivetran_deleted = false

)

select *
from final
