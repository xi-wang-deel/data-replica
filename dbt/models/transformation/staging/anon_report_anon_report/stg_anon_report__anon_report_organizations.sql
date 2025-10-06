-- stg_anon_report__anon_report_organizations.sql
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
        id as anon_report_organization_id,
        deel_organization_id,

        -- Strings
        name,
        organization_url,
--         logo_s3_key,
--         policy_s3_key,
--         big_logo_s3_key,
--         primary_color,

        -- Numerics

        -- Booleans
        enable_anonymous_report as is_anonymous_report_enabled,

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('anon_report_anon_report', 'anon_report_organizations') }}
    where _fivetran_deleted = false
)

select *
from final
