-- dim_worker_document_requirements_breakdown.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'onboarding',
        tags = ['hourly', 'product']
    )
}}

with contract_types as (
    select
        dt.worker_document_requirement_id,
        dt.document_template_id,
        ht.value::string as hiring_type
    from {{ ref('int_worker_document_requirements_templates') }} as dt,
        lateral flatten(input => dt.hiring_types) as ht
)

select
    {{ dbt_utils.generate_surrogate_key(['ct.worker_document_requirement_id', 'ct.hiring_type', 'wdl.country']) }} as unique_key,
    ct.worker_document_requirement_id,
    ct.hiring_type,
    wdl.country
from
    contract_types as ct
    left join {{ ref('stg_deel_public__document_templates_locations') }} as wdl
        on ct.document_template_id = wdl.document_template_id
