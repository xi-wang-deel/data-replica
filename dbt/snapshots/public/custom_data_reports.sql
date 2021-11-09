{% snapshot custom_data_reports_snapshot %}

{{ config(
    tags = ['deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'custom_data_reports_id',
    strategy = 'timestamp',
    updated_at = '_fivetran_synced',
  )
}}

select
    id as custom_data_reports_id,
    sourcereportid as source_report_id,
    profileid as profile_id,
    cellnamestoinclude as cell_names_to_include,
    name as name,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_synced,
    _fivetran_deleted,
    current_timestamp() as dbt_snapshot_at -- do not use for dbt test!!
from
     {{source('deel_public', 'customdatareports')}}

{% endsnapshot %}