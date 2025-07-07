-- stg_google_sheets_deel__big_dot_course_activity.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['bi_daily'],
    enabled = False
) }}

with final as (
    select
        -- IDs
        _row as unique_course_id,

        -- Strings
        username as user_email_address,
        user_segment,
        region,
        direct_manager,
        manager_email,
        course_name,
        course_enrollment_status,
        keyword,
        product,

        -- Numbers
        training_material_time,
        course_progress,
        final_score,

        -- Booleans
        course_required as is_course_required,
        completion_date is not null as is_course_completed,

        -- Dates
        enrollment_date::date as enrollment_date,
        completion_date::date as completion_date,
        course_first_access_date::date as course_first_access_date,
        course_last_access_date::date as course_last_access_date,

        -- Timestamps
        _fivetran_synced
    from {{ source('google_sheets_inhouse_ingestion', 'big_dot_course_activity') }}
)

select *
from final
