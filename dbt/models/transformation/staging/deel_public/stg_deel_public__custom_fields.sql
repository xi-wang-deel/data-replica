-- stg_deel_public__custom_fields.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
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
)

select *
from final
