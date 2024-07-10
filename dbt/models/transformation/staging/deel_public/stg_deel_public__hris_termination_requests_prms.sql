-- stg_deel_public__hris_termination_requests_prms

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
        {{ dbt_utils.generate_surrogate_key(['termination_details_id', 'icp_profile_id']) }} as unique_key,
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
