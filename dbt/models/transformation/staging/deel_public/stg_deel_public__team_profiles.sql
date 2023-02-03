{{
  config(
    materialized = 'view',
    schema = 'deel_public',
  )
}}

select
    profileid as profile_id,
    role
from {{ source('deel_public', 'teamprofiles') }}
