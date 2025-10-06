-- stg_deel_public__i9_sections_2.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'id',
    tags = ['hourly']
  ) }}

with final as (
    select
    -- IDs
        id,
        contract_id,
        i9_representative_invitation_id,
        reviewer_id,

        -- Strings
        representative_zip,
        null::varchar as employee_last_name,
        null::varchar as employee_middle_name,
        representative_title,
        representative_first_name,
        null::varchar as employee_citizenship,
        representative_city,
        supporting_document_type,
        representative_business_name,
        representative_last_name,
        representative_business_address,
        rejection_reason,
        documents_additional_info,
        representative_state,
        null::varchar as employee_first_name,
        status,

        -- Numerics

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,
        -- Dates

        -- Timestamps
        rejected_at::timestamp_tz as rejected_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        approved_at::timestamp_tz as approved_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

    -- Semi-structured data

    from {{ source('deel_public_stream', 'i9_sections_2') }}
    where "_meta/op" != 'd'
)

select *
from final
