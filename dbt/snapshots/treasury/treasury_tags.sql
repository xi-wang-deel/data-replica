{% snapshot treasury_tags_snapshot %}

{{ config(
    tags = ['daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'tag_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select 
    id as tag_id,
    name,
    comment,


    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_treasury', 'tags') }}

{% endsnapshot %}
