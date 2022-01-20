{% snapshot tax_forms_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'tax_form_id',
    strategy = 'check',
    check_cols = ['_fivetran_synced'],
  )
}}

select
    t.id as tax_form_id,
    t.ClientId as client_id,
    t.ContractorId as contractor_id,
    t.TeamId as team_id,
    t.LegalEntityId as legal_entity_id,
    t.ContractId as contract_id,
    t.extra as tax_form_extra,
    t.type as tax_form_type,
    t.data,
    t.createdAt as created_at,
    t.submittedAt as submitted_at,
    t.deletedAt as deleted_at,
    t._fivetran_deleted,
    t._fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'taxforms') }} t

{% endsnapshot %}