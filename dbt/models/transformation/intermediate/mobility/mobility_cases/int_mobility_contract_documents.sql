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
        {{ dbt_utils.generate_surrogate_key(['cases.contract_oid', 'pds.document_id']) }} as unique_key,
        cases.contract_oid,
        cases.created_at as case_created_at,
        pds.document_id,
        document_types.document_type_name,
        contains(types.case_type_name, 'EOR') as is_eor_mobility_document,
        types.case_type_name
    from {{ ref('stg_deel_mobility__process_document_submissions') }} as pds
        inner join {{ ref('stg_deel_mobility__processes') }} as process
            on pds.process_id = process.process_id
        inner join {{ ref('stg_deel_mobility__cases') }} as cases
            on process.case_id = cases.case_id
        inner join {{ ref('stg_deel_mobility__documents') }} as documents
            on pds.document_id = documents.document_id
        inner join {{ ref('stg_deel_mobility__document_types') }} as document_types
            on documents.document_type_id = document_types.document_type_id
        left join {{ ref('stg_deel_mobility__case_types') }} as types
            on cases.case_type_id = types.case_type_id
    -- only fetching documents that are part of a closed case
    where
        cases.status = 'CLOSED'
        and cases.new_case_id is null
        and cases.closure_reason_type is null
)

select * from final
