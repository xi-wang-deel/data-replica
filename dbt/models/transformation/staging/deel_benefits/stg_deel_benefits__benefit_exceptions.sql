-- stg_deel_benefits__benefit_exceptions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_benefits',
    tags = ['hourly']
  )
}}

with final as (

    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['benefit_id', 'country_code', 'organization_id']) }} as unique_key,
        benefit_id,
        organization_id,

        -- Strings
        country_code,
        participation,

        -- Numerics
        try_to_number(from_work_hours_per_week::varchar) as from_work_hours_per_week,
        try_to_number(to_work_hours_per_week::varchar) as to_work_hours_per_week,

        -- Booleans
        skip_discrimination as is_skip_discrimination_enabled

    from
        {{ source('deel_benefits_stream', 'benefit_exceptions') }}
    where "_meta/op" != 'd'

)

select *
from final
