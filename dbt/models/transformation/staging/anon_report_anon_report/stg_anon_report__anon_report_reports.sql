-- stg_anon_report__anon_report_reports.sql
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
        id as anon_report_id,
        anon_report_organization_id,
        case_id,
        category_id,

        -- Strings
        status,
        category,
        recurrence_type,
--         title,
--         description,
--         passcode,
--         reported_individuals,
--         witnesses,
--         reporter_full_name,
--         reporter_who_you_are,
--         reporter_email,
--         outcome_description,
--         evidence_s3_keys,

        -- Numerics

        -- Booleans

        -- Dates
        incident_date,

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('anon_report_anon_report', 'anon_report_reports') }}
    where _fivetran_deleted = false
)

select *
from final
