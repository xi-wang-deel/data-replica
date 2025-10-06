-- stg_deel_hr__hris_profile_demographics.sql

{{ config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as hris_profile_demographic_id,
        hris_profile_id,
        hris_profile_demographic_option_id,

        -- Strings
        other_value,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'new_hris_profile_demographics') }}
    where "_meta/op" != 'd'
)

select *
from final
