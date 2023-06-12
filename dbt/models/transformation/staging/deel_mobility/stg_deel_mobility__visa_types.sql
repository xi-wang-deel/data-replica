--stg_deel_mobility__visa_types.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with source as (
    select *
    from {{ source('deel_mobility', 'visa_types') }}
    where _fivetran_deleted = false
),

requirements_1 as (
    select
        s.id,
        f.value:requirement::string as visa_requirements,
        f.value:sector::string as sector,
        f.value:timeline:max::float as maximum_timeline,
        f.value:timeline:min::float as minimum_timeline,
        f.value:salary:currency::string as salary_currency,
        f.value:salary:min::float as salary_minimum,
        f.value:fees as fees_json
    from
        source as s,
        lateral flatten(input => s.requirements) as f
    qualify row_number() over (partition by s.id order by salary_minimum) = 1
),


/* --unused cte for now. Will come back and use / refactor later
requirements_2 as (
    select
        s.id,
        f.value:requirement::string as visa_requirements,
        f.value:sector::string as sector,
        f.value:timeline:max::float as maximum_timeline,
        f.value:timeline:min::float as minimum_timeline,
        f.value:salary:currency::string as salary_currency,
        f.value:salary:min::float as salary_minimum,
        f.value:fees as fees_json
    from
        source as s,
        lateral flatten(input => s.requirements) as f
    qualify row_number() over (partition by s.id order by salary_minimum) = 2
),

     */

final as (
    select
        --ids
        s.id,

        --strings
        s.country,
        s.name,
        r.visa_requirements,
        r.salary_currency,

        --numerics
        r.salary_minimum,
        r.maximum_timeline,
        r.minimum_timeline,

        --booleans
        s.sponsored_by_deel::boolean as is_sponsored_by_deel,

        --dates

        --timestamps
        s.created_at,
        s.updated_at,
        s._fivetran_synced,

        --semi-structured data
        r.fees_json

    from
        {{ source('deel_mobility', 'visa_types') }} as s
        left join requirements_1 as r
            on r.id = s.id
)

select *
from final
