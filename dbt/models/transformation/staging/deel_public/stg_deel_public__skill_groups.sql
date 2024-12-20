-- stg_deel_public__skill_groups.sql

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
        id as skill_group_id,

        -- Strings
        name as skill_group_name,

        -- Booleans

        -- Timestamps
        created_at as skill_group_created_at,
        updated_at as skill_group_updated_at,
        _fivetran_synced as fivetran_synced_at

    from {{ source('deel_public', 'skill_groups') }}
    where _fivetran_deleted = false

)

select *
from final
