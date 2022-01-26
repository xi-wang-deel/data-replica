
{% snapshot zd_jira_links_snapshot %}

{{ config(
    tags = ['zendesk_api_links', 'zendesk_snapshot'],
    target_schema = 'dbt_zendesk',
    unique_key = 'link_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}


select 
    id as link_id,
    issue_id,
    issue_key,
    ticket_id,
    created_at,
    updated_at,
    url
from 
    {{ source('api', 'zd_jira_links') }}

{% endsnapshot %}