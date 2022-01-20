{% snapshot tax_form_extras_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'tax_form_extras_id',
    strategy = 'check',
    check_cols = ['_fivetran_synced'],
  )
}}

select
    {{ dbt_utils.surrogate_key(['taxYear', 'LegalEntityId','ContractorId']) }} as tax_form_extras_id,
    t.LegalEntityId as legal_entity_id,
    t.ContractorId as contractor_id,
    t.taxYear as tax_year,
    t.extra as tax_form_extra,
    t.createdAt as created_at,
    t.updatedAt as updated_at,
    t._fivetran_deleted,
    t._fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'taxformextras') }} t

{% endsnapshot %}

