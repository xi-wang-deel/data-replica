--stg_deel_mobility__visa_applicants.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with final as (
    select
        --ids
        v.id,
        v.profile_id,

        --strings
        v.highest_education_level,
        v.residence_country,
        v.nationality,
        v.linked_in_url,
        array_to_string(v.citizenship, ',') as citizenship,

        --numerics
        v.dependents,

        --dates
        v.birth_date,

        --timestamps
        v.created_at,
        v.updated_at,
        v._fivetran_synced,

        --semi-structured data
        v.additional_details

    from {{ source('deel_mobility', 'visa_applicants') }} v
    where v._fivetran_deleted = false
)

select *
from final
