{% snapshot product_reviews_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'review_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    id as review_id,
    product,
    data as additional_info,
    profileid as profile_id,
    rating,
    action,
    category,
    message,
    message_category,
    team_name,
    open_replay_session_id,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('deel_public', 'productreviews') }}

{% endsnapshot %}
