{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

select
    user_id as profile_id,
    status,
    paid_at
from {{ source('deel_public', 'invoice') }}
