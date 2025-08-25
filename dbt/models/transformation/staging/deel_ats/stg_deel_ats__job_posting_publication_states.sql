-- stg_deel_ats__job_posting_publication_states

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
        id as job_posting_publication_states_id,

        -- IDs
        created_by_hris_organization_user_id,
        job_posting_publication_id,
        organization_id,

        -- Strings
        error_message,
        state_slug,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats_stream', 'job_posting_publication_states') }}
    where "_meta/op" != 'd'
)

select *
from final
