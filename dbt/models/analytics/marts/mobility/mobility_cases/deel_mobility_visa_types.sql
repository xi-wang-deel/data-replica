-- deel_mobility_visa_types.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    tags = ['hourly']
  )
}}

with country_support as (
    select
        country_code,
        count_if(contains(support_type, 'EOR')) as country_eor_visa_supports,
        count_if(contains(support_type, 'STANDALONE')) as country_standalone_visa_supports
    from
        {{ ref('stg_deel_mobility__visa_types') }}
    group by
        1
),

final as (
    select
        types.id,
        requir.id as requirement_id,
        types.country_code,
        country.deel_region,
        country_support.country_eor_visa_supports > 0 as country_has_eor_support,
        country_support.country_standalone_visa_supports > 0 as country_has_standalone_support,
        types.name,
        types.fee_currency,
        types.fee,
        types.support_type,
        types.visa_requirements,
        types.salary_currency,
        types.salary_minimum,
        types.maximum_timeline,
        types.minimum_timeline,
        types.is_sponsored_by_deel,
        types.created_at,
        types.updated_at,
        requir.salary as salary_required,
        requir.salary_currency as currency_required,
        requir.education_level as education_level_required,
        requir.experience as experience_required,
        requir.age as age_required,
        requir.employment_duration as employment_duration_required
    from
        {{ ref('stg_deel_mobility__visa_types') }} as types
        left join {{ ref('stg_deel_mobility__visa_requirements') }} as requir
            on types.id = requir.visa_type_id
        left join {{ ref('dim_country') }} as country
            on types.country_code = country.alpha_2
        left join country_support
            on types.country_code = country_support.country_code
)

select *
from
    final
