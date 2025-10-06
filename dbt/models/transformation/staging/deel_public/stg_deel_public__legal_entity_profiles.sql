-- stg_deel_public__legal_entity_profiles.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'legal_entity_profiles',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as legal_entity_profile_id,
        legal_entity_id,
        profile_id,
        role_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data
    from {{ source('deel_public_stream', 'legal_entity_profiles') }}
    where
        "_meta/op" != 'd'
        and {{ filter_out_test_profile_id('profile_id') }}
        and {{ filter_out_test_entity_id('legal_entity_id') }}
)

select *
from final
