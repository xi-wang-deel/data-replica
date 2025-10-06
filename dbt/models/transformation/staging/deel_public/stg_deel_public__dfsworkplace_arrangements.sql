-- stg_deel_public__dfsworkplace_arrangements

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (

    select
        -- Primary Key
        id as dfsworkplace_arrangement_id,

        -- IDs
        contract_id,
        organization_id,

        -- Strings
        work_site,
        workplace_arrangement_type,
        tax,
        job_category,
        frequency,

        -- Numerics
        working_days_per_month,
        amount,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'dfsworkplace_arrangements') }}
    where "_meta/op" != 'd'
)

select *
from final
