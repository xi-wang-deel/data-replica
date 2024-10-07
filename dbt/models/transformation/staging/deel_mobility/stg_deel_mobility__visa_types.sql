--stg_deel_mobility__visa_types

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with source as (
    select
        *
        rename (id as visa_type_id)
    from {{ source('deel_mobility', 'visa_types') }}
    where _fivetran_deleted = false
),

requirements_1 as (
    select
        s.visa_type_id,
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
    qualify row_number() over (partition by s.visa_type_id order by salary_minimum) = 1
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
        types.visa_type_id,

        --strings
        types.country_code,
        types.name,
        requir.visa_requirements,
        requir.salary_currency,
        types.fee_currency,

        --numerics
        types.fee,
        requir.salary_minimum,
        requir.maximum_timeline,
        requir.minimum_timeline,

        --booleans
        types.sponsored_by_deel::boolean as is_sponsored_by_deel,

        --dates

        --timestamps
        types.created_at,
        types.updated_at,
        types._fivetran_synced,

        --semi-structured data
        types.support_type,
        requir.fees_json

    from
        source as types
        left join requirements_1 as requir
            on types.visa_type_id = requir.visa_type_id
)

select *
from final
