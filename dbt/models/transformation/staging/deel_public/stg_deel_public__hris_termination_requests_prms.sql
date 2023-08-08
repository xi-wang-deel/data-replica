-- stg_deel_public__hris_termination_requests_prms.sql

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
        termination_details_id,
        icp_profile_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'hris_termination_requests_prms') }}
    where _fivetran_deleted = false
)

select *
from final
