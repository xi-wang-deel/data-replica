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
        transaction_monthly_volume,
        status,

        -- Numerics

        -- Booleans
        is_person_with_significant_control,
        is_declaration_confirmed,

        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        _fivetran_synced,
        formation_date

        -- Semi-structured data

        -- Other

    from {{ source('deel_cdd', 'cdd_supplementals') }}
    where
        _fivetran_deleted = false
        and
        deleted_at is null
)

select *
from final
