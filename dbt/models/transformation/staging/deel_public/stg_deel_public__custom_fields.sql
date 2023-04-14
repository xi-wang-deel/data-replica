{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
    custom_field_id,
    team_id,
    organization_id,
    name,
    type,
    filed_values,
    created_at,
    updated_at
from {{ active_snapshot('custom_fields_snapshot') }}
