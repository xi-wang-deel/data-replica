--stg_deel_peo__peo_file_submissions.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_file_submission_id,
        public_id as peo_file_submission_public_id,
        peo_file_id,
        deel_owner_profile_id,
        deel_reviewer_profile_id,
        contract_requirement_id,
        deel_contract_id,

        -- Strings
        reviewer,
        update_notes,
        rejection_reason,
        status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        rejected_at::timestamp_tz as rejected_at,
        approved_at::timestamp_tz as approved_at,
        archived_at::timestamp_tz as archived_at

        -- Semi-structured data

    from {{ source('deel_peo_stream', 'peo_file_submissions') }}
    where "_meta/op" != 'd'
)

select *
from final
