-- stg_bigdot_deel__courses

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'bigdot_deel',
    tags = ['people']
  )
}}

with final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['username', 'course_name', 'enrollment_date', 'completion_date', '_row']) }} as unique_key,

        -- IDs
        user_id,
        course_id,

        -- Strings
        username,
        course_type,
        full_name,
        course_code,
        course_name,
        user_status,

        -- Numerics
        _row,

        -- Booleans
        lower(overdue)::boolean as is_overdue,

        -- Dates
        try_to_date(end_of_validity) as end_of_validity,
        try_to_date(completion_date) as completion_date,
        try_to_date(first_access_date) as first_access_date,

        -- Timestamps
        inserted_at,
        enrollment_date as enrollment_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'big_dot') }}
)

select *
from final
