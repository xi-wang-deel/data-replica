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
        -- IDs
        id as hris_profile_demographic_id,
        hris_profile_id,
        hris_profile_demographic_option_id,

        -- Strings
        other_value,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public_stream', 'new_hris_profile_demographics_live') }}
    where "_meta/op" != 'd'
)

select *
from final
