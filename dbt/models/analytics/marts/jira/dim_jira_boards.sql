{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"],
    persist_docs={"relation": true, "columns": true}
) }}

with boards as (
    select
        ib.issue_id as issue_id,
        b.board_id,
        b.board_name,
        b.board_type
    from
        {{ ref('stg_jira_deel__issue_board') }} as ib
        left join {{ ref('stg_jira_deel__board') }} as b
            on b.board_id = ib.board_id
)

select *
    from boards