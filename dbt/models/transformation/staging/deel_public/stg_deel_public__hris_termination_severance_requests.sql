-- stg_deel_public__hris_termination_severance_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as hris_termination_severance_request_id,
        termination_details_id,

        -- Strings
        currency,
        time_unit,
        state,
        type,

        -- Numerics
        amount,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'hris_termination_severance_requests') }}
    where _fivetran_deleted = false
)

select *
from final
