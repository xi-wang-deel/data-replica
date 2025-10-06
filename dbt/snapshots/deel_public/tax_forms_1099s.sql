{% snapshot tax_form_1099s_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'tax_form_1099s_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select
    t.id as tax_form_1099s_id,
    t.taxformid as tax_form_id,
    t.formid as form_id,
    t.taxyear as tax_year,
    t.status as tax_form_status,
    t.data,
    t.createdat as created_at,
    t.submittedat as submitted_at,
    t.deletedat as deleted_at,
    t."_meta/op" = 'd' as _fivetran_deleted,
    t._record_merged_at::timestamp_tz as _fivetran_synced
from 
    {{ source('deel_public_stream', 'taxform1099s') }} t

{% endsnapshot %}
