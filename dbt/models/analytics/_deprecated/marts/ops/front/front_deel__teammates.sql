-- front_deel__teammates.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['front'],
    enabled = false
) }}

with teammates as (
    select *
    from {{ ref('stg_front_deel__teammate') }}
),

team_teammates as (
    select *
    from {{ ref('stg_front_deel__team_teammate') }}
),

teams as (
    select *
    from {{ ref('stg_front_deel__team') }}
),

final as (
    select
        -- IDs
        tm.teammate_id,

        -- Strings
        tm.teammate_email,
        tm.teammate_username,
        tm.teammate_first_name,
        tm.teammate_last_name,
        t.team_name,

        -- Numerics
        -- Booleans
        tm.is_teammate_admin,
        tm.is_teammate_available

        -- Dates
        -- Timestamps
        -- Semi-structured data

    from teammates as tm
        left join team_teammates as tt
            on tm.teammate_id = tt.teammate_id
        left join teams as t
            on tt.team_id = t.team_id
)

select * from final
