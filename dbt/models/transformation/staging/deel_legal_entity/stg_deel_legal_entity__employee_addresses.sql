-- stg_deel_legal_entity__employee_addresses.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_legal_entity',
    unique_key = 'employee_address_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as employee_address_id,
        legal_entity_id::string as legal_entity_id,
        employment_id,
        work_location_id::string as work_location_id,
        home_address_id::string as home_address_id,
        work_address_id::string as work_address_id,
        organization_id::string as organization_id,

        -- Strings
        public_id::string as public_id,

        -- Numerics

        -- Booleans
        pending as is_pending,
        is_pending = false and end_date is null as is_employee_address_active,

        -- Dates
        start_date::date as start_date,
        end_date::date as end_date,

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at

    from {{ source('deel_legal_entity_stream', 'employee_addresses') }}
    where
        "_meta/op" != 'd'
)

select *
from final
