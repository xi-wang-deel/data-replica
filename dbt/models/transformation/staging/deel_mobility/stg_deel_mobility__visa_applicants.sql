--stg_deel_mobility__visa_applicants.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with final as (
    select
        --ids
        id as visa_applicant_id,
        profile_id,

        --strings
        highest_education_level,
        residence_country,
        nationality,
        linked_in_url,
        array_to_string(citizenship, ',') as citizenship,

        --numerics
        dependents,

        --dates
        birth_date,

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced,

        --semi-structured data
        additional_details

    from {{ source('deel_mobility', 'visa_applicants') }}
    where _fivetran_deleted = false
)

select *
from final
