-- employee_tax_documents.sql

{{
  config(
    materialized = 'view',
    unique_key = 'employee_tax_document_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        employee_tax_document_id,
        contract_oid,
        eor_contract_id,
        gp_contract_id,
        hris_contract_id,
        peo_contract_id,
        contractor_profile_id,
        employee_profile_id,
        tax_document_package_id,
        client_legal_entity_id,
        rejected_by_id,
        uploader_id,
        first_approval_user_id,
        last_approval_user_id,
        published_by,

        -- Strings
        status,
        file,
        document_type,
        country,
        experience_type,
        year,

        -- Numbers
        count_total_active_peo_contracts,
        count_total_active_eor_contracts,
        count_total_active_gp_contracts,
        count_total_active_hris_contracts,

        -- Booleans
        is_active_now, -- the null are cases with contract deleted or tax document REJECTED without contract ID

        -- Dates

        -- Timestamps
        first_approval_at,
        last_approval_at,
        published_at,
        rejected_at,
        created_at,
        updated_at

    from
        {{ ref('int_employee_tax_documents') }}
)

select *
from final
