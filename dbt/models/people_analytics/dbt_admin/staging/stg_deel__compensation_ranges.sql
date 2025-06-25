-- stg_deel__compensation_ranges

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

        -- Strings
        new_hire_grant_amount,
        department,
        new_hire_grant,
        trim(job_title) as job_title,
        trim(job_profile) as job_profile,
        currency,
        us_eeo_category,
        job_level,
        ote_split,
        sub_department as finance_department,
        ote,

        -- Numerics
        min::float as min_point_comp,
        _row,
        country_tier::number as country_tier,
        mid::float as mid_point_comp,
        max::float as max_point_comp,

        -- Booleans

        -- Dates

        -- Timestamps
        inserted_at as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'compensation_ranges') }}
)

select *
from final
