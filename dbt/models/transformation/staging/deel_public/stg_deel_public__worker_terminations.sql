-- stg_deel_public__worker_terminations

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id,

        -- IDs
        custom_termination_reason_id,
        hris_profile_id,
        resignation_reason_id,
        termination_reason_id,
        custom_resignation_reason_id,
        requestor_id,
        approval_request_id,
        termination_impact_id,

        -- Strings
        type,
        status,
        details,

        -- Numerics
        updated_by,

        -- Booleans
        active,
        termination_during_probation,
        eligible_for_rehire,
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        last_date_of_work::timestamp_tz as last_date_of_work

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'worker_terminations') }}
    where "_meta/op" != 'd'
)

select *
from final
