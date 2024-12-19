-- int_peo_compliance_document_submissions.sql

{{
  config(
    materialized = 'table',
    unique_key = 'contract_id',
    schema = 'contracts',
    tags = ['hourly'],
  )
}}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['contracts.contract_id', 'contract_req.contract_requirement_id', 'submissions.peo_file_submission_id']) }}
            as unique_key,
        contracts.contract_id,
        contract_req.contract_requirement_id,
        submissions.peo_file_submission_id,
        contract_req.title,
        contract_req_p_t.required_type,
        submissions.peo_file_submission_id is not null as is_submitted,
        contract_req_p_t.required_type = 'REQUIRED_CAN_SUBMIT_LATER' as is_required_in_30_days,
        contract_req_p_t.required_type = 'REQUIRED_NOW' as is_required_immediately,
        contract_req_p_t.required_type = 'OPTIONAL' as is_optional,
        submissions.created_at as submitted_at

    from {{ ref('int_contracts') }} as contracts
        left join {{ ref('stg_deel_public__contract_requirements') }} as contract_req
            on
                (contracts.contract_country = contract_req.country or contracts.contract_country is null)
                and (contracts.contract_state = contract_req.state or contract_req.state is null)
        inner join {{ ref('stg_deel_public__contract_requirement_product_types') }} as contract_req_p_t
            on
                contract_req.contract_requirement_id = contract_req_p_t.contract_requirement_id
                and contract_req_p_t.product_type = 'peo_employee'
        left join {{ ref('stg_deel_peo__peo_file_submissions') }} as submissions
            on
                contract_req.contract_requirement_id = submissions.contract_requirement_id
                and contracts.contract_id = submissions.deel_contract_id
    where contracts.contract_type_main = 'peo'

)

select *
from final
