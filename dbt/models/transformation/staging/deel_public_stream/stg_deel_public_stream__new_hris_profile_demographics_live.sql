-- stg_deel_public_stream__new_hris_profile_demographics_live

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
        id as hris_profile_demographic_id,

        -- IDs
        hris_profile_id,
        hris_profile_demographic_option_id,

        -- Strings
        "_meta/op" as meta_op,
        other_value,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        flow_published_at,
        created_at,
        updated_at

    from {{ source('deel_public_stream', 'new_hris_profile_demographics_live') }}
    where "_meta/op" != 'd'
)

select *
from final
