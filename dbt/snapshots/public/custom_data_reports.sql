{% snapshot custom_data_reports_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'custom_data_reports_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- snapshot is disabled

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
    _fivetran_deleted
from
     {{ source('deel_public', 'customdatareports') }}

{% endsnapshot %}
