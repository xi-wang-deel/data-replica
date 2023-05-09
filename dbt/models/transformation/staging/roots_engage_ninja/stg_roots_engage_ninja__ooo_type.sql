-- stg_roots_engage_ninja__ooo_type.sql

{{ config(
    materialized = 'view',
    schema = 'roots_engage_ninja',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as engage_ninja_ooo_type_id,
        company_id,
        hris_id,
        uuid,

        -- Strings
        name,
        hris_units,

        -- Numerics

        -- Booleans
        active as is_active,
        is_archived,
        is_public_holiday,
        is_pto,

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced
    from {{ source('engage_ninja', 'ninja_oootype') }}
    where
        _fivetran_deleted = FALSE
        and company_id = '1169' -- pulls Deel data only
)

select *
from final

