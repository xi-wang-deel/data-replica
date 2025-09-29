-- stg_deel_public__contractor_files.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with last_update_at as (
    select
        profile_id,
        requirement_id,
        max(dbt_updated_at)::timestamp_tz as last_updated_at
    from {{ ref('contractor_files_snapshot') }}
    group by 1, 2
),

final as (
    select
        -- IDs
        cf.id as file_id,
        cf.profileid as profile_id,
        cf.requirementid as requirement_id,

        -- Strings
        cf.filename as file_name,
        cf.filenames as file_names,
        cf.status,
        null as rejection_reason,
        cf.update_notes,
        cf.source,
        cf.documenttype as document_type,
        cf.ai_override_justification,
        cf.ai_validation_result,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        cf.createdat::timestamp_tz as created_at,
        cf.approvedat::timestamp_tz as approved_at,
        l.last_updated_at::timestamp_tz as last_updated_at

        -- Semi-structured data

    from
        {{ source('deel_public_stream', 'contractorfiles') }} as cf
        left join last_update_at as l
            on l.profile_id = cf.profileid
            and l.requirement_id = cf.requirementid
    where cf."_meta/op" != 'd'
)

select *
from final
