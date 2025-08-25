-- stg_deel_managed_hr__country_activations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_managed_hr',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as country_activation_id,
        product_activation_id,
        status_changed_by as status_changed_by_user_id,

        -- Strings
        status,
        country_code,

        --Booleans

        -- Timestamps
        status_updated_at::timestamp_tz as status_updated_at,
        start_date::timestamp_tz as start_date,
        end_date::timestamp_tz as end_date,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_managed_hr_stream', 'country_activations') }}
    where "_meta/op" != 'd'
)

select *
from final
