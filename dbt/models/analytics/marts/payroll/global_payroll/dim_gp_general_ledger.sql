-- dim_gp_general_ledger.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with gl_template as (
    select *
    from {{ ref('stg_deel_employment__global_ledger_report_templates') }}
),

gl_report as (
    select *
    from {{ ref('stg_deel_employment__global_ledger_reports') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['glt.gp_gl_template_id', 'glr.gp_gl_report_id']) }} as unique_key,
        glt.gp_gl_template_id,
        glr.gp_gl_report_id,
        glt.payroll_legal_entity_id,
        glr.payroll_package_external_id,

        -- strings
        glt.consolidation_type,
        glt.posting_date_type,
        glt.file_generation_format,
        glt.category,
        glt.gp_gl_template_name,

        -- numerics
        -- booleans
        -- dates
        -- timestamps
        glt.created_at as template_created_at,
        glr.created_at as report_created_at,
        glr.updated_at as report_updated_at,
        glt.updated_at as template_updated_at,
        glt.deleted_at as template_deleted_at

        -- Semi-structured data

    from gl_template as glt
        left join gl_report as glr
            on glt.gp_gl_template_id = glr.gp_gl_template_id
)

select *
from final
