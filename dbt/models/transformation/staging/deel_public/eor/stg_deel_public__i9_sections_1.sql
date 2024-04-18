-- stg_deel_public__i9_sections_1.sql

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
        created_at,
        updated_at,
        approved_at,
        rejected_at,
        authorized_to_work_until,
        _fivetran_deleted,
        _fivetran_synced

    -- Semi-structured data

    from {{ source('deel_public', 'i9_sections_1') }}
    where _fivetran_deleted = false
)

select *
from final
