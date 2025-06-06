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
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'job_criterias') }}
    where _fivetran_deleted = false
)

select *
from final
