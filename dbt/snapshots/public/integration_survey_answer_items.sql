{% snapshot integration_survey_answer_items_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'answer_item_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select
    id as answer_item_id,
    integration_survey_answer_id as answer_id,
    category_value,
    selected_option_value,
    selected_option_free_text,
    created_at,
    null as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('deel_public', 'integration_survey_answer_items') }}

{% endsnapshot %}
