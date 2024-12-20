-- stg_deel_public__skill_options.sql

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
        id as skill_option_id,

        -- Strings
        name as skill_option_name,
        lower(type) as skill_option_type,

        -- Booleans

        -- Timestamps
        created_at as skill_option_created_at,
        updated_at as skill_option_updated_at,
        _fivetran_synced as fivetran_synced_at

    from {{ source('deel_public', 'skill_options') }}
    where _fivetran_deleted = false

)

select *
from final
