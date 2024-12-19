-- fact_peo_compliance_document_submissions.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'peo',
    unique_key = 'deel_contract_id',
    tags = ['hourly'],
  )
}}

-- De-duplicate to keep only the first submission
with final as (

    select
        unique_key,
        contract_id,
        contract_requirement_id,
        peo_file_submission_id,
        title,
        required_type,
        is_submitted,
        is_required_in_30_days,
        is_required_immediately,
        is_optional,
        submitted_at
    from {{ ref('int_peo_compliance_document_submissions') }}
    qualify row_number() over (partition by contract_requirement_id, contract_id order by submitted_at) = 1

)

select *
from final
