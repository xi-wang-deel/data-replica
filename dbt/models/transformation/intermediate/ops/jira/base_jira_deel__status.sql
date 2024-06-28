-- base_jira_deel__status.sql

{{ config(
    materialized = 'table',
    schema = 'jira_deel',
    tags = ['jira']
) }}

with

status as (
    select *
    from {{ ref('stg_jira_deel__status') }}
),

status_category as (
    select *
    from {{ ref('stg_jira_deel__status_category') }}
),

final as (
    select
        status.id as status_id,
        status.description as status_description,
        status.name,
        status.status_name,
        status.status_category_id,
        status_category.name as status_category_name

    from
        status

        left join status_category
            on status.status_category_id = status_category.id
)

select *
from final
