-- deel_mobility_file_exports.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'file_export_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        exports.file_export_id,
        exports.external_pdf_template_id,
        exports.process_id,
        exports.document_id,
        exports.submission_ids,
        exports.name,
        templates.name as template_type,
        exports.created_at,
        exports.updated_at
    from
        {{ ref('stg_deel_mobility__file_exports') }} as exports
        left join {{ ref('stg_deel_form_builder__pdf_templates') }} as templates
            on exports.external_pdf_template_id = templates.pdf_template_id
)

select *
from final
