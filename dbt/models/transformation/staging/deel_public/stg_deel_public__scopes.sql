-- stg_deel_public__scopes.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as scope_of_work_id,
        teamid as team_id,
        profileid as profile_id,
        created_by as creator_profile_id,
        updated_by as updater_profile_id,

        -- Strings
        title,
        content,

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at


    from {{ source('deel_public', 'scopes') }}
    where
        _fivetran_deleted = false
)

select *
from final
