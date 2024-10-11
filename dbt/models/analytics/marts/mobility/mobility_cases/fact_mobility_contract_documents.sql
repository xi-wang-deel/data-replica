-- fact_mobility_contract_documents

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'file_export_id',
    tags = ['hourly', 'mobility']
  )
}}


with final as (
    select
        unique_key,
        contract_oid,
        document_type_id,
        document_id,
        expiry_date,
        sponsored_by
    from {{ ref('int_mobility_contract_documents') }}
)

select * from final
