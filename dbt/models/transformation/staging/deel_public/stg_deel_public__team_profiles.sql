-- stg_deel_public__team_profiles.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        profileid as profile_id,
        role
    from {{ source('deel_public', 'teamprofiles') }}
)

select *
from final
