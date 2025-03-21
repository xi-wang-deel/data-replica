-- template_mappings

{{
  config(
    materialized = 'view',
    unique_key = 'share_authorization_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        template_mapping_id,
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
        created_at,
        updated_at

        -- Semi-structured data

        -- Other
    from {{ ref('stg_deel_payments_admin__template_mappings') }}
)

select *
from final
