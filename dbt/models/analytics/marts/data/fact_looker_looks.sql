-- fact_looker_looks.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with final as (

    select

        -- Primary Key
        look_id,
        folder_id,

        -- IDs


        -- Strings
        folder_name,
        folder_path,
        folder_category,
        folder_creator_email,
        look_title,
        look_description,


        --numerics
        look_view_count,
        look_favorite_count,


        --booleans
        iff(days_since_last_accessed > 90, false, true) as was_used_in_the_last_90_days,

        -- Dates
        days_since_last_accessed,


        -- Timestamps
        last_accessed_at

        -- Semi-structured Data

    from
        {{ ref('int_looker_looks') }}
)

select *
from final
