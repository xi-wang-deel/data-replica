-- stg_deel__compensation_data

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['people']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        mid_point_comp,

        -- Strings
        new_hire_grant,
        job_level,
        job_title,
        seniority_level,
        comp_currency,
        job_profile,
        ote_split,
        us_eeo_cat,

        -- Numerics
        country_tier,
        new_hire_grant_amount,
        max_point_comp,
        min_point_comp,
        _row,

        -- Booleans
        ote_bool::boolean as has_ote,
        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets', 'compensation_data') }}
)

select *
from final
