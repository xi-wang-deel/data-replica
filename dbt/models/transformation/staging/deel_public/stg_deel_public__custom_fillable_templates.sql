-- stg_deel_public__custom_fillable_templates.sql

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
        id as custom_fillable_template_id,
        external_template_id,

        -- Strings
        filename,
        alias,

        -- Booleans
        submitted as is_submitted,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'compliance_deel_fillable_templates') }}
    where _fivetran_deleted = false
)

select *
from final
