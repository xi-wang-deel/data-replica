-- stg_jira_deel__issue_link.sql

{{
  config(
    materialized = 'table',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}
with base as (
    select
        id,
        flow_document['fields']['issuelinks'] as issue_links,
        flow_published_at
    from {{ source('jira_stream', 'issues') }}
),

flattened as (
    select
        base.id as issue_id,
        il.value:inwardIssue:id::int as inward_related_issue_id,
        il.value:type:inward::string as inward_relationship,
        il.value:outwardIssue:id::int as outward_related_issue_id,
        il.value:type:outward::string as outward_relationship,
        base.flow_published_at
    from base,
        lateral flatten(input => base.issue_links) as il
),

unified as (
    select
        issue_id,
        inward_related_issue_id as related_issue_id,
        inward_relationship as relationship,
        flow_published_at
    from flattened
    where inward_related_issue_id is not null

    union all

    select
        issue_id,
        outward_related_issue_id as related_issue_id,
        outward_relationship as relationship,
        flow_published_at
    from flattened
    where outward_related_issue_id is not null
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['issue_id', 'related_issue_id', 'relationship']) }} as unique_key,
        issue_id,
        related_issue_id,

        -- Strings
        relationship,
        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        flow_published_at as _fivetran_synced

        -- Semi-structured data


    from
        unified
    qualify row_number() over (partition by issue_id, related_issue_id, relationship order by flow_published_at desc) = 1
)

select *
from final
