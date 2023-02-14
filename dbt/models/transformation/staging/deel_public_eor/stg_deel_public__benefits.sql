{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
  id as benefit_id,
  name,
  description,
  created_at,
  updated_at
from {{ source('deel_public', 'benefits') }}
where _fivetran_deleted = false
