-- credit_control_organization_documents.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['daily']
) }}

with final as (
    select *
    from {{ ref('stg_deel_credit_control__organization_documents') }}
)

select * from final
