-- manual_vs_product_background_checks.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product'],
    persist_docs={"relation": true, "columns": true}
) }}

with manual_bg_checks as (

    select
         issue_id as background_check_id,
         status_name as status,
         created_at::date as created_date,
        'manual' as type
    from
        {{ ref('int_jira_deel__issues') }}
    where
        issue_type = initcap('background') || ' ' || lower('check request')
        and
            project_key = upper('gsc')

),

automated_bg_checks as (

    select
        background_check_id,
        status,
        created_at::date as created_date,
        'automatic' as type
    from {{ ref('fact_background_checks') }}

),

union_tables as (

    select * from manual_bg_checks
        union all
    select * from automated_bg_checks

),

final as (

    select
        background_check_id,
        case
            when status in ('WAITING_CONTRACTOR_SIGNATURE', 'In Progress', 'IN_PROGRESS', 'REQUESTED') then 'in_progress'
            when status in ('COMPLETE', 'Done') then 'complete'
            when status in ('CANCELLED', 'Cancel') then 'cancelled'
            when status in ('Waiting on the candidate', 'REQUESTED', 'READY_TO_BE_REQUESTED') then 'not_yet_started'
        end as status,
        created_date,
        type
    from union_tables

)

select * from final
