-- stg_deel_public__i9_sections_1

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
        reviewer_id,

        -- Strings
        arn_uscis_number,
        preparer_or_translator_zip,
        city,
        us_ssn,
        signature,
        i94_number,
        additional_document_type,
        preparer_or_translator_address,
        preparer_or_translator_city,
        street,
        rejection_reason,
        state,
        legal_status,
        first_name,
        email,
        zip,
        last_name,
        middle_name,
        other_last_name,
        preparer_or_translator_first_name,
        preparer_or_translator_state,
        phone,
        preparer_or_translator_last_name,
        passport_number,
        passport_issuing_country,
        apartment,
        status,

        -- Numerics

        -- Booleans
        preparer_or_translator,

        -- Dates
        dob,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        approved_at::timestamp_tz as approved_at,
        rejected_at::timestamp_tz as rejected_at,
        authorized_to_work_until::timestamp_tz as authorized_to_work_until,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced

    -- Semi-structured data

    from {{ source('deel_public_stream', 'i9_sections_1') }}
    where "_meta/op" != 'd'
)

select *
from final
