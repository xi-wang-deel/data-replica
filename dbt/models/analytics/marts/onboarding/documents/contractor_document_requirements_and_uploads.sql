-- contractor_document_requirements_and_uploads.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'onboarding',
        tags = ['hourly', 'product']
    )
}}

with final as (
    select
        unique_key,
        contract_requirement_id,
        profile_id,
        contract_id,
        profile_created_at,
        company_type,
        country,
        has_required_docs,
        is_active_now,
        contract_created_at,
        type,
        title,
        description,
        has_file_upload,
        file_id,
        file_name,
        status,
        created_at,
        approved_at

    from {{ ref('int_contractor_document_requirement_spine') }}
    where is_active_now = true
    qualify row_number() over (partition by contract_requirement_id, profile_id order by contract_created_at desc) = 1
)

select *
from final
