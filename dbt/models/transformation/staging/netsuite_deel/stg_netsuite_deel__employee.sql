-- stg_netsuite_deel__employee

{{
  config(
    materialized = 'view',
    schema = 'netsuite',
    unique_key = 'employee_id',
    tags = ['daily']
  )
}}


with final as (
    select
        -- IDs
        id as employee_id,
        externalid as external_id,
        -- Strings
        email,
        firstname as first_name,
        lastname as last_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

    from {{ source('netsuite2', 'employee') }}
    where
        _fivetran_deleted = false
        and date_deleted is null
)

select *
from final
