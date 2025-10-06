--stg_deel_peo__peo_clients.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id,
        deel_address_id as deel_client_address_id,
        prism_client_id,
        deel_entity_id,
        fed_id_number,

        -- Strings
        primary_peo,
        status_code,
        payroll_rep,
        service_type,
        deliver_checks,
        corporation_type,
        client_name,
        legal_name,

        -- Numerics

        -- Booleans
        is_active,
        is_new_instance,
        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        active_date::timestamp_tz as activated_at,
        deactivated_date::timestamp_tz as deactivated_at,
        prism_sync_date::timestamp_tz as prism_synced_at,
        status_date::timestamp_tz as status_updated_at

        -- Semi-structured data


    from {{ source('deel_peo_stream', 'peo_clients') }}
    where "_meta/op" != 'd'
)

select *
from final
