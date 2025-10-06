{% snapshot integration_survey_answers_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'answer_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    id as answer_id,
    answered_by_id,
    organization_id,
    skipped,
    created_at,
    updated_at,
    null as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('deel_public', 'integration_survey_answers') }}

{% endsnapshot %}
