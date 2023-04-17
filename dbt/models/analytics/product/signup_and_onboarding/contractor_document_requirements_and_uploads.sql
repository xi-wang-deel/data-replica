-- contractor_document_requirements_and_uploads.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'product',
        tags = ['hourly', 'product']
    )
}}

with final as (
    select
        unique_key,
        contract_requirement_id,
        profile_id,
        company_type,
        country,
        type,
        title,
        is_optional,
        is_required_for_payroll,
        is_required_in_30_days,
        description,
        has_file_upload,
        file_id,
        file_name,
        status,
        created_at,
        approved_at

    from {{ ref('int_contractor_document_requirement_spine') }}
)

select *
from final
