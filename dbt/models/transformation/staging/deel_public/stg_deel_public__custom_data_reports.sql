-- stg_deel_public__custom_data_reports.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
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
    from {{ source('deel_public', 'customdatareports') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
