-- fact_poa_documents.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'transform']
) }}

with final as (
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
        updated_at,
        case
            when datediff('day', created_at,current_date()) > 30 then ' 30 days +'
            else to_char(created_at, 'yyyy-mm-dd')
        end as created_date_category --Column for back-office cleanliness dashboard
    from {{ ref('stg_deel_public__proof_of_address_documents') }}
)

select *
from final
