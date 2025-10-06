-- stg_deel_hr__hris_organization_demographic_configs.sql

{{ config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as hris_organization_demographic_config_id,
        organization_id,

        -- Strings
        demographic_option_type,

        -- Booleans
        is_enabled,
        is_all_selected,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'hris_organization_demographic_configs') }}
    where "_meta/op" != 'd'

)

select *
from final
