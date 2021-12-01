{{ config(
    materialized = "table",
    schema = "jira",
    tags = ["jira"]
) }}

with boards as (
    select
        ib.issue_id as issue_id,
        b.id as board_id,
        b.name as board_name,
        b.type as board_type
    from
        {{ source('jira','issue_board') }} as ib
        left join {{ source('jira','board') }} as b
            on b.id = ib.board_id
)

select *
    from boards