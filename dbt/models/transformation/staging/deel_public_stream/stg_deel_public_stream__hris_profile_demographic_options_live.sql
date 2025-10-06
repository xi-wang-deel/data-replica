-- stg_deel_public_stream__hris_profile_demographic_options_live

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source']
  )
}}

with final as (
    select
        -- Primary Key
        id as hris_profile_demographic_option_id,
        -- IDs

        -- Strings
        demographic_option_type,
        name,
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        flow_published_at,
        updated_at,
        created_at

    from {{ source('deel_public_stream', 'hris_profile_demographic_options_live') }}
    where "_meta/op" != 'd'
)

select *
from final
