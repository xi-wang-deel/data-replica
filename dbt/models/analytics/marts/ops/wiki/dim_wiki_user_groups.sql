-- dim_wiki_user_groups.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_wiki',
    unique_key = 'user_group_id',
    tags = ['daily']
  )
}}

with groups as (
    select *
    from {{ ref('stg_deel_wiki__groups') }}
),


final as (
    select
        -- IDs
        ug.user_group_id,
        ug.user_id,
        ug.group_id,
        -- Strings

        -- Numerics
        g.group_name,

        -- Booleans

        -- Dates

        -- Timestamps
        g.group_created_at,
        g.group_updated_at


        -- Semi-structured data

    from {{ ref('stg_deel_wiki__user_groups') }} as ug
        left join groups as g
            on ug.group_id = g.group_id
)

select *
from final
