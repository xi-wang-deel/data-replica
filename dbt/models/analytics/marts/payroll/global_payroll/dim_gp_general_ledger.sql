-- dim_gp_general_ledger.sql

{{ config(
    materialized = 'table',
    unique_key = 'gp_gl_template_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with template as (
    select *
    from {{ ref('stg_deel_employment__global_ledger_report_templates') }}
),

report as (
    select *
    from {{ ref('stg_deel_employment__global_ledger_reports') }}
),

final as (
    select
        -- IDs
        template.gp_gl_template_id,
        template.payroll_legal_entity_id,
        report.payroll_package_external_id,

        -- strings
        template.consolidation_type,
        template.posting_date_type,
        template.file_generation_format,
        template.category,
        template.gp_gl_template_name,

        -- numerics
        -- booleans
        -- dates
        -- timestamps
        template.created_at as template_created_at,
        report.created_at as report_created_at,
        report.updated_at as report_updated_at,
        template.updated_at as template_updated_at,
        template.deleted_at as template_deleted_at

        -- Semi-structured data

    from template
        left join report
            on template.gp_gl_template_id = report.gp_gl_template_id
)

select *
from final
