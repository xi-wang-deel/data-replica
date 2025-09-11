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
        country,
        department,
        manager_or_individual_contributor,
        job_family,
        job_family_group,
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
        try_to_decimal(replace(replace(new_hire_grant_amount, '$'), ',')) as new_hire_grant_amount,
        try_to_decimal(replace(replace(min, '$'), ',')) as min_point_comp,
        _row,
        try_to_decimal(country_tier) as country_tier,
        try_to_decimal(replace(replace(mid, '$'), ',')) as mid_point_comp,
        try_to_decimal(replace(replace(max, '$'), ',')) as max_point_comp,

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
