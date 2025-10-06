-- stg_deel_public__skills.sql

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
        id as skill_id,
        skill_group_id,

        -- Strings
        name as skill_name,
        description as skill_description,
        lower(type) as skill_type,

        -- Booleans

        -- Timestamps
        created_at as skill_created_at,
        updated_at as skill_updated_at,
        _fivetran_synced as fivetran_synced_at

    from {{ source('deel_public', 'skills') }}
    where _fivetran_deleted = false

)

select *
from final
