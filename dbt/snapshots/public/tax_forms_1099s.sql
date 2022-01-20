{% snapshot tax_form_1099s_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'tax_form_1099s_id',
    strategy = 'check',
    check_cols = ['_fivetran_synced'],
  )
}}

select
    t.id as tax_form_1099s_id,
    t.TaxFormId as tax_form_id,
    t.formId as form_id,
    t.taxYear as tax_year,
    t.status as tax_form_status,
    t.data,
    t.createdAt as created_at,
    t.submittedAt as submitted_at,
    t.deletedAt as deleted_at,
    t._fivetran_deleted,
    t._fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('deel_public', 'taxform1099s') }} t

{% endsnapshot %}