{% snapshot accounting_vendors_snapshot %}

{{ config(
    tags = ['accounting_snapshot', 'snapshot'],
    target_schema = 'deel_accounting',
    unique_key = 'vendor_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as vendor_id,
    integrationid as accounting_integration_id,
    providerid as provider_id,
    reference,
    nullIf(replace("GROUP", 'team:', ''), '') as team_id,
    name,
    currency,
    data,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_accounting', 'vendors') }} v
where 
    exists (select 1 from {{ ref('accounting_integrations_snapshot') }} i where i.accounting_integration_id = v.accounting_integration_id)


{% endsnapshot %}