{% snapshot hr_employee_mappings_snapshot %}

{{ config(
    tags = ['hourly', 'hr_snapshot', 'snapshot'],
    target_schema = 'deel_hr',
    unique_key = 'employee_mapping_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}
-- noqa: disable=L014

select 
    id as employee_mapping_id,
    integrationid as hr_integration_id,
    providerid as provider_id,
    reference,
    nullif(replace("GROUP", 'team:', ''), '') as team_id,
    name,
    lastsync,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at as _fivetran_synced
from
    {{ source('deel_hr_stream', 'employeemappings') }} e
where
    exists (select 1 as v from {{ ref('deel_hr__integrations_snapshot') }} i where i.hr_integration_id = e.integrationid)

{% endsnapshot %}
