-- stg_deel_mobility__h1b_visa_customers.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = 'unique_key',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        cast(id as string) as unique_key,

        -- Strings
        employer,
        zip_code,

        -- Numerics
        initial_approval,
        initial_denial,
        continuing_approval,
        continuing_denial,
        initial_approval + initial_denial + continuing_approval + continuing_denial as total_requests,

        -- Booleans

        -- Dates
        fiscal_year

        -- Timestamps

        -- Semi-structured data

    from {{ ref('h1b_visa_customers') }}
    where employer is not null
)

select *
from final
