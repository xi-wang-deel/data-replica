-- fact_wiki_page_feedbacks.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_wiki',
    unique_key = 'page_view_id',
    tags = ['daily']
  )
}}

with wiki_users as (
    select *
    from {{ ref('stg_deel_wiki__users') }}
),


final as (
    select
        -- IDs
        pf.page_feedback_id,
        pf.page_id,
        pf.user_id,

        -- Strings
        wu.user_name as page_feedback_submitter_name,
        pf.page_feedback,
        pf.feedback_resolution,
        pf.feedback_status,

        -- Numerics
        pf.page_feedback_rating,


        -- Booleans

        -- Dates

        -- Timestamps
        pf.page_feedback_created_at


        -- Semi-structured data

    from {{ ref('stg_deel_wiki__page_feedbacks') }} as pf
        left join wiki_users as wu
            on pf.user_id = wu.user_id
    where pf.user_id is not null
)

select *
from final
