--stg_deel_peo__peo_general_employer_questionnaires.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_general_employer_questionnaires_id,
        public_id,
        external_entity_id,
        signature_id,
        benefit_submission_file_id,

        -- Strings
        job_title,
        census_entry,

        -- Numerics

        -- Booleans
        had_some_health_serious_last_5_years,
        have_anyone_passing_some_health_plan_care,
        have_anyone_some_advised_medical_care,
        have_anyone_pregnant,
        have_over_100_lives_benefit,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        {{ fivetran_estuary_variant_mapping('illness') }} as illness

    from {{ source('deel_peo_stream', 'peo_general_employer_questionnaires') }}
    where "_meta/op" != 'd'
)

select *
from final
