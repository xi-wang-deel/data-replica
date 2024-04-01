-- stg_deel_mobility__case_process_configs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = '',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as case_process_config_id,
        case_type_id,
        process_type_id,

        -- Strings
        "ORDER" as config_order,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility', 'case_process_configs') }}
    where
        _fivetran_deleted = false
)

select *
from final
