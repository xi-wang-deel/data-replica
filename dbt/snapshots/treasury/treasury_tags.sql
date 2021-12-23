{% snapshot treasury_tags_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'tag_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as tag_id,
    name,
    comment,


    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_treasury', 'tags') }}

{% endsnapshot %}