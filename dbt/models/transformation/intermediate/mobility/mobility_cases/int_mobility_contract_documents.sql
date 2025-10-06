-- int_mobility_contract_documents

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'case_id',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['cases.contract_oid', 'versions.document_id']) }} as unique_key,
        coalesce(cases.contract_oid, wallets.contract_oid) as contract_oid,
        cases.case_type_id,
        cases.created_at as case_created_at,
        wallets.document_type_id,
        versions.document_id,
        versions.expiry_date,
        versions.created_at as document_created_at,
        versions.sponsored_by
    from {{ ref('stg_deel_mobility__immigration_wallets') }} as wallets
        inner join {{ ref('stg_deel_mobility__immigration_wallet_versions') }} as versions
            on wallets.immigration_wallet_id = versions.immigration_wallet_id
        inner join {{ ref('stg_deel_mobility__cases') }} as cases
            on versions.case_id = cases.case_id
        inner join {{ ref('stg_deel_mobility__immigration_document_requirements') }} as requirements
            on
                wallets.immigration_document_requirement_id = requirements.immigration_document_requirement_id
                and lower(requirements.requirement_type) = 'visa_or_work_permit'
)

select * from final
