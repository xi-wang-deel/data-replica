--stg_deel_peo__peo_agreements.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
        -- Semi-structured data



    from {{ source('deel_peo_stream', 'peo_agreements') }}
    where "_meta/op" != 'd'
)

select *
from final
