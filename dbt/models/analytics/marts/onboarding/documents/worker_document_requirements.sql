-- worker_document_requirements.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'onboarding',
        tags = ['hourly', 'product']
    )
}}

with uploaded_files as (
    select
        worker_document_requirement_id,
        count(distinct worker_document_file_id) as total_uploaded_files
    from
        {{ ref('stg_deel_public__worker_document_files') }}
    group by
        1
),

final as (
    select
        df.worker_document_requirement_id,
        df.organization_id,
        df.file_id,
        df.template_id,
        df.creator_id,
        df.name,
        df.description,
        df.hiring_types,
        df.action_required,
        df.document_type,
        df.template_type,
        df.deel_template_type,
        df.who_should_sign_document,
        df.expected_quantity_of_files,
        df.number_worker_signatures,
        uf.total_uploaded_files,
        df.is_required,
        df.has_client_signature,
        df.has_worker_signature,
        df.required_since,
        df.disabled_at,
        df.created_at,
        df.updated_at
    from
        {{ ref('int_worker_document_requirements_templates') }} as df
        left join uploaded_files as uf
            on df.worker_document_requirement_id = uf.worker_document_requirement_id
)

select *
from
    final
