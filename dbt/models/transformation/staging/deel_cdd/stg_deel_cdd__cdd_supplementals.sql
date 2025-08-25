-- stg_deel_cdd__cdd_supplementals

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
        id as cdd_supplementals_id,

        -- IDs
        cdd_core_id,
        organization_id,

        -- Strings
        null::varchar as transaction_monthly_volume,
        status,

        -- Numerics

        -- Booleans
        is_person_with_significant_control,
        is_declaration_confirmed,

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        formation_date::timestamp_tz as formation_date

        -- Semi-structured data

        -- Other

    from {{ source('deel_cdd_stream', 'cdd_supplementals') }}
    where
        "_meta/op" != 'd'
        and
        deleted_at is null
)

select *
from final
