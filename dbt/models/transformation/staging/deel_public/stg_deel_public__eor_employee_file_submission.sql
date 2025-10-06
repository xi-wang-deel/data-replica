-- stg_deel_public__eor_employee_file_submission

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
        id as submission_id,
        profile_id,
        requirement_id as contract_requirement_id,

        -- Strings
        document_type,
        rejection_reason,
        status,
        update_notes,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        approved_at::timestamp_tz as approved_at,
        rejected_at::timestamp_tz as rejected_at,
        archived_at::timestamp_tz as archived_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        filenames

    from {{ source('deel_public_stream', 'eor_employee_file_submission') }}
    where "_meta/op" != 'd'
)

select *
from final
