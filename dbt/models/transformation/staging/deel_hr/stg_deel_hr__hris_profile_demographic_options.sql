-- stg_deel_hr__hris_profile_demographic_options.sql

{{ config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as demographic_option_id,
        name as demographic_option_name,
        demographic_option_type,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'hris_profile_demographic_options') }}
    where "_meta/op" != 'd'
)

select *
from final
