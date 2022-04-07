{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

select
    poa_document_id,
    profile_id,
    uploaded_by_agent_id,
    reference_number,
    original_file_name,
    translation_key,
    translation_content_type,
    status,
    type,
    key,
    content_type,
    issued_at,
    created_at,
    updated_at
from 
    {{ active_snapshot('proof_of_address_documents_snapshot') }}
