-- fact_mobility_process_document_submissions

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'process_document_submission_id',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select
        submi.process_document_submission_id,
        submi.process_id,
        submi.author_id,
        submi.created_at,
        submi.document_id,
        submi.status,
        reasons.rejection_reason_name,
        docus.owner_id as document_owner_id,
        docus.document_type_id,
        docus.created_at as document_created_at
    from {{ ref('stg_deel_mobility__process_document_submissions') }} as submi
        left join {{ ref('stg_deel_mobility__documents') }} as docus
            on submi.document_id = docus.document_id
        left join {{ ref('stg_deel_mobility__rejection_reasons') }} as reasons
            on submi.rejection_reason_id = reasons.rejection_reason_id
)

select * from final
