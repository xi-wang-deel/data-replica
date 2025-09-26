-- stg_deel_cdd__cdd_users

{{
  config(
    materialized = 'view',
    schema = 'deel_cdd',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as cdd_user_id,

        -- IDs
        middle_name,
        tax_id,
        cdd_core_id,
        address_id,
        organization_id,

        -- Strings
        citizenship,
        last_name,
        first_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        dob::timestamp_tz as dob,
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        try_parse_json(responsibilities::varchar) as responsibilities

        -- Other

    from {{ source('deel_cdd_stream', 'cdd_users') }}
    where
        "_meta/op" != 'd'
        and
        deleted_at is null
)

select *
from final
