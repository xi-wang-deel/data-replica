{% snapshot zendesk_support_deel__zd_users_snapshot %}

{{ config(
    tags = ['zendesk_snapshot', 'zendesk_support'],
    target_schema = 'zendesk_support',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    updated_at='updated_at',
    invalidate_hard_deletes=True,
  )
}}


select
    {{ dbt_utils.star(source('zendesk_support', 'user')) }}
from
    {{ source('zendesk_support', 'user') }}

{% endsnapshot %}