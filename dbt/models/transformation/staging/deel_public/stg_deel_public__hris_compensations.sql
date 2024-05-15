-- stg_deel_public__hris_compensations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as hris_compensation_id,
        hris_employment_id,

        -- Strings
        case
            when scale = 'H' then 'hourly'
            when scale = 'Y' then 'annual'
            else lower(scale)
        end as scale,
        currency,
        compensation_type::string as compensation_type,

        -- Numerics
        rate,

        -- Booleans

        -- Dates

        -- Timestamps
        to_timestamp_ntz(created_at) as created_at,
        to_timestamp_ntz(updated_at) as updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'hris_compensations') }}
    where _fivetran_deleted = false
)

select *
from final
