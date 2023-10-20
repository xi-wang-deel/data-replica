--stg_deel_peo__peo_agreements.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with final as (
    select
        -- IDs
        id as peo_agreement_id,
        public_id as peo_agreement_public_id,
        signature_id,
        file_submission_id,
        employee_profile_id,

        -- Strings
        type as peo_agreement_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data



    from {{ source('deel_peo', 'peo_agreements') }}
    where _fivetran_deleted = false
)

select *
from final
