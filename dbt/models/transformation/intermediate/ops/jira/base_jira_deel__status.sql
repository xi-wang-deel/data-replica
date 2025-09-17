-- base_jira_deel__status

{{ config(
    materialized = 'table',
    schema = 'ops',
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
        -- IDs
        status.id as status_id,
        status.status_category_id,

        -- Strings
        status.description as status_description,
        status.name,
        status.status_name,
        status_category.name as status_category_name

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data


    from
        status

        left join status_category
            on status.status_category_id = status_category.id
)

select *
from final
