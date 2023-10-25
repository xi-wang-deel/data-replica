{% snapshot accounting_vendors_snapshot %}

{{ config(
    tags = ['hourly', 'accounting_snapshot', 'snapshot'],
    target_schema = 'deel_accounting',
    unique_key = 'vendor_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

select 
    id as vendor_id,
    integrationid as accounting_integration_id,
    providerid as provider_id,
    reference,
    nullif(replace("GROUP", 'team:', ''), '') as team_id,
    name,
    currency,
    data,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_accounting', 'vendors') }} v
where 
    exists (select 1 as v from {{ ref('deel_accounting__integrations_snapshot') }} i where i.accounting_integration_id = v.integrationid)

{% endsnapshot %}
