-- eor_compliance_documents_all.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zapier',
    tags = ['daily']
) }}

with dim_eor_contracts as (

    select *
    from {{ ref('dim_eor_contracts') }}

),

dim_contracts as (

    select *
    from {{ ref('dim_contracts') }}

),

dim_country as (

    select *
    from {{ ref('dim_country') }}

),

fact_eor_compliance_documents as (

    select *
    from {{ ref('fact_eor_compliance_documents') }}

),

fact_compliance_docs_validation_logs as (

    select *
    from {{ ref('fact_compliance_docs_validation_logs') }}

),

final as (

    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key([
            'eor_contracts.eor_contract_id',
            'eor_compliance_documents.unique_key',
            'coalesce(cast(fact_compliance_docs_validation_logs.compliance_doc_validation_id as string), \'NO_VALIDATION_LOG\')'
        ]) }} as eor_compliance_documents_all_id,

        -- IDs
        employee_contract.contract_oid,
        eor_contracts.eor_contract_id,

        -- Strings
        contract.admin_dash_link,
        eor_contracts.worker_name as employee_legal_name,
        eor_compliance_documents.title,
        country.name as country,
        eor_compliance_documents.first_rejection_reason,
        contract.status,
        eor_contracts.eor_type,
        fact_compliance_docs_validation_logs.document_type,
        eor_compliance_documents.file_document_type,
        eor_contracts.onboarding_active_compliance_docs_status,
        contract.company_name,

        -- Numerics


        -- Booleans
        eor_compliance_documents.is_delivered,

        -- Dates
        eor_contracts.start_date,

        -- Timestamps
        eor_contracts.onboarding_active_employee_provided_compliance_docs_timestamp_last_attempt,
        eor_contracts.onboarding_active_ex_approved_compliance_docs_timestamp_last_attempt,
        eor_contracts.onboarding_ex_rejected_compliance_docs_timestamp

        -- Semi-structured data


        -- Other


    from dim_eor_contracts as eor_contracts
        left join dim_contracts as contract
            on eor_contracts.contract_id = contract.contract_id
        left join dim_country as country
            on eor_contracts.eor_country_code = country.alpha_2
        left join dim_contracts as employee_contract
            on eor_contracts.eor_employee_contract_id = employee_contract.contract_id
        left join fact_eor_compliance_documents as eor_compliance_documents
            on eor_contracts.eor_contract_id = eor_compliance_documents.eor_contract_id
        left join fact_compliance_docs_validation_logs as fact_compliance_docs_validation_logs
            on eor_contracts.eor_employee_contract_id = fact_compliance_docs_validation_logs.contract_id
    where
        eor_contracts.eor_type in ('affiliate', 'deel', 'partner')
        and (not eor_contracts.is_internal or eor_contracts.is_internal is null)
        and (not eor_contracts.is_duplicate or eor_contracts.is_duplicate is null)
        and eor_compliance_documents.is_delivered = true
        and eor_compliance_documents.title not in ('Employee Agreement', 'Proof of employment eligibility')
    group by all

)

select *
from final
