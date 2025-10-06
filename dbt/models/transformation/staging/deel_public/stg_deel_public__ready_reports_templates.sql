-- stg_deel_public__ready_reports_templates.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as ready_report_template_id,
        created_by as created_by_user_id,

        -- Strings
        name as report_template_name,
        report_type,
        country_code,
        -- Numerics

        -- Booleans
        is_eor,
        is_gp,
        is_completed,



        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi structured data
        raw_data_content,
        content::array as content,
        raw_data_file_key,
        functions::array as functions


    from {{ source('deel_public_stream', 'ready_reports_templates') }}
    where
        "_meta/op" != 'd'
)

select *
from final
