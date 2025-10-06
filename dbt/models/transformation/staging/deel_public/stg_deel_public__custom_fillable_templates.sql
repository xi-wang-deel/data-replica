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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'compliance_deel_fillable_templates') }}
    where "_meta/op" != 'd'
)

select *
from final
