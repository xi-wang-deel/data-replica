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
    t.clientid as client_id,
    t.contractorid as contractor_id,
    t.teamid as team_id,
    t.legalentityid as legal_entity_id,
    t.contractid as contract_id,
    t.extra as tax_form_extra,
    t.type as tax_form_type,
    t.data,
    t.createdat as created_at,
    t.submittedat as submitted_at,
    t.deletedat as deleted_at,
    t._fivetran_deleted,
    t._fivetran_synced
from 
    {{ source('deel_public', 'taxforms') }} t

{% endsnapshot %}
