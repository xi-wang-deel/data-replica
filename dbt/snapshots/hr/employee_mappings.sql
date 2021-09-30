{% snapshot hr_employee_mappings_snapshot %}

{{ config(
    tags = ['hr_snapshot', 'snapshot'],
    target_schema = 'deel_hr',
    unique_key = 'employee_mapping_id',
    strategy='timestamp',
    updated_at='_fivetran_synced',
  )
}}

select 
    id as employee_mapping_id,
    integrationid as hr_integration_id,
    providerid as provider_id,
    reference,
    nullIf(replace("GROUP", 'team:', ''), '') as team_id,
    name,
    lastsync,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_hr', 'employeemappings') }} e
where
    exists (select 1 from {{ ref('hr_integrations_snapshot') }} i where i.hr_integration_id = e.hr_integration_id)

{% endsnapshot %}

