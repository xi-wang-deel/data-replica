{% snapshot tax_form_extras_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'tax_form_extras_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled.

select
    {{ dbt_utils.generate_surrogate_key(['taxyear', 'legalentityid','contractorid']) }} as tax_form_extras_id,
    t.legalentityid as legal_entity_id,
    t.contractorid as contractor_id,
    t.taxyear as tax_year,
    t.extra as tax_form_extra,
    t.createdat as created_at,
    t.updatedat as updated_at,
    t._fivetran_deleted,
    t._fivetran_synced
from 
    {{ source('deel_public', 'taxformextras') }} t

{% endsnapshot %}

