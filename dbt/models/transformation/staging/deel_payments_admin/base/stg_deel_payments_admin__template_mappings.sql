-- stg_deel_payments_admin__template_mappings

{{
  config(
    materialized = 'view',
    schema = 'deel_payments_admin',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as template_mapping_id,
        -- IDs
        template_id,
        organization_id,
        legal_entity_id,
        requester_profile_id,

        -- Strings
        provider,
        currency,
        status,
        country,
        rail,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_payments_admin_stream', 'template_mappings') }}
    where "_meta/op" != 'd'
)

select *
from final
