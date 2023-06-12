--stg_deel_mobility__support_requests.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}


with final as (
    select
        --ids
        id,
        jira_issue_id,
        authorization_id,
        assessment_id,
        assignee_id,
        reporter_id,

        --strings
        jira_issue_url,
        request_type,
        description,

        --numerics

        --dates
        expiration_date,

        --timestamps
        created_at,
        updated_at,
        _fivetran_synced

        --semi-structured

    from {{ source('deel_mobility', 'support_requests') }}
    where _fivetran_deleted = false
)

select *
from final
