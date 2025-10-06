-- stg_anon_report__anon_report_report_replies.sql
{{
  config(
    materialized = 'view',
    schema = 'anon_report',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as anon_report_reply_id,
        anon_report_report_id as anon_report_id,
        anon_report_case_manager_id,
        anon_report_organization_id,

        -- Strings
        message_kind,
--         reply,
--         attachment_s3_key,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('anon_report_anon_report', 'anon_report_report_replies') }}
    where _fivetran_deleted = false
)

select *
from final
