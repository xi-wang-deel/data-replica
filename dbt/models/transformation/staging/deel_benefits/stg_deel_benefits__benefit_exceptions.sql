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
        from_work_hours_per_week,
        to_work_hours_per_week,

        -- Booleans
        skip_discrimination as is_skip_discrimination_enabled

    from
        {{ source('deel_benefits', 'benefit_exceptions') }}
    where _fivetran_deleted = false

)

select *
from final



