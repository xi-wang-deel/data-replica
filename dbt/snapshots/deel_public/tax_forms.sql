{% snapshot tax_forms_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'tax_form_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    t.id as tax_form_id,
    null::number as client_id,
    t.contractorid as contractor_id,
    null::number as team_id,
    t.legalentityid as legal_entity_id,
    null::number as contract_id,
    null::number as tax_form_extra,
    t.type as tax_form_type,
    t.data,
    t.createdat::timestamp_tz as created_at,
    t.submittedat::timestamp_tz as submitted_at,
    t.deletedat::timestamp_tz as deleted_at,
    t."_meta/op" = 'd' as _fivetran_deleted,
    t._record_merged_at::timestamp_tz as _fivetran_synced
from 
    {{ source('deel_public_stream', 'taxforms') }} t

{% endsnapshot %}
