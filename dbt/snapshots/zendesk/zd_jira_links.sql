
{% snapshot zd_jira_links_snapshot %}

{{ config(
    tags = ['zendesk_api_links', 'zendesk_snapshot'],
    target_schema = 'DBT_zendesk',
    unique_key = 'link_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled


select 
    id as link_id,
    ticket_id,
    issue_id,
    issue_key,
    created_at,
    updated_at,
    url
from 
    {{ source('api', 'zd_jira_links') }}

{% endsnapshot %}
