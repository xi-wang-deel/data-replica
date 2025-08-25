-- stg_deel_ats__job_criterias

{{
  config(
    materialized = 'view',
    schema = 'deel_ats',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as job_criterias_id,
        -- IDs
        job_id,
        organization_id,

        -- Strings
        title,
        description,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats_stream', 'job_criterias') }}
    where "_meta/op" != 'd'
)

select *
from final
