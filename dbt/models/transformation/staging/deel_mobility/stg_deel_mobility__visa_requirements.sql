-- stg_deel_mobility_visa_requirements.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with final as (
    select
        --ids
        id,
        visa_type_id,

        --strings
        education_level,
        experience,
        employment_duration,
        salary_currency,

        --numerics
        salary,
        age

        --booleans

        --dates

        --timestamps

        --semi-structured data

    from
        {{ source('deel_mobility', 'visa_requirements') }}
    where
        _fivetran_deleted = false
)

select *
from
    final
