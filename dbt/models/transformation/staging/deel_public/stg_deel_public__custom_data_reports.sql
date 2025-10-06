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
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        deletedat::timestamp_tz as deleted_at,
        flow_published_at::timestamp_tz as _fivetran_synced,
        "_meta/op" = 'd' as _fivetran_deleted
    from {{ source('deel_public_stream', 'customdatareports') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
