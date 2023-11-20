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
        id as custom_field_id,
        teamid as team_id,
        organizationid as organization_id,
        field_placement,
        name,
        type,
        "VALUES" as filed_values,
        createdat as created_at,
        updatedat as updated_at
    from {{ source('deel_public', 'customfields') }}
    where _fivetran_deleted = false
)

select *
from final
