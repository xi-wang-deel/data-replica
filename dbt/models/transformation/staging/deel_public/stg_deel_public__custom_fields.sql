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
        -- IDs
        id as custom_field_id,
        teamid as team_id,
        organizationid as organization_id,

        -- Strings
        field_placement,
        description,
        "VALUES" as filed_values,
        defaultvalue as default_value,
        provided_by as provided_by_client_or_worker,
        name,
        type,

        -- Booleans
        required as is_required,
        is_enabled,
        is_sensitive,

        -- Array
        only_for_worker_types,

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at

    from {{ source('deel_public', 'customfields') }}
    where _fivetran_deleted = false
)

select *
from final
