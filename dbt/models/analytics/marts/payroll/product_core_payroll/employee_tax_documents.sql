-- employee_tax_documents.sql

{{
  config(
    materialized = 'table',
    unique_key = 'employee_tax_document_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core_payroll',
    tags = ['hourly']
  )
}}

with final as (
    select
        d.employee_tax_document_id,
        d.eor_contract_id,
        c.contract_oid,
        d.tax_document_package_id,
        dp.client_legal_entity_id,
        d.rejected_by_id,
        d.uploader_id,
        d.gp_contract_id,
        da.user_id as approved_by_id,
        d.published_by,
        d.status,
        d.file,
        dp.document_type,
        dp.country,
        dp.experience_type,
        dp.year,
        da.approved_at,
        d.published_at,
        d.rejected_at,
        d.created_at,
        d.updated_at
    from
        {{ ref('stg_deel_public__employee_tax_documents') }} as d
        left join {{ ref('stg_deel_public__employee_tax_document_approvals') }} as da
            on
                d.published_by = da.user_id
                and d.employee_tax_document_id = da.employee_tax_document_id
        left join {{ ref('stg_deel_public__employee_tax_document_packages') }} as dp
            on d.tax_document_package_id = dp.employee_tax_document_package_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on d.eor_contract_id = ec.eor_contract_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on ec.contract_id = c.contract_id
)

select *
from final
