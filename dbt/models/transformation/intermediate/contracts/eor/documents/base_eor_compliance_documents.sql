-- base_eor_compliance_documents.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with contract_requirements as (

    select
        cr.contract_requirement_id,
        cr.title,
        cr.country,
        cr.legal_status,
        cr.description,
        crpt.required_type,
        crpt.required_type = 'OPTIONAL' as is_optional,
        cr.deel_fillable,
        cr.template,
        cr.state,
        cr.is_required_for_payroll,
        cr.is_required_in_30_days,
        cr.is_obsolete,
        cr.exclude_for_global_payroll,
        cr.pages
    from {{ ref('stg_deel_public__contract_requirements') }} as cr
        left join {{ ref('stg_deel_public__contract_requirement_product_types') }} as crpt
            on cr.contract_requirement_id = crpt.contract_requirement_id
    where crpt.product_type in ('employee', 'direct_employee')
    qualify row_number() over (partition by cr.contract_requirement_id order by crpt.created_at desc) = 1

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ec.eor_contract_id', 'cr.contract_requirement_id']) }} as unique_key,
        ec.eor_contract_id,
        ec.worker_profile_id as employee_profile_id,
        cr.contract_requirement_id,
        cr.title,
        cr.country,
        cr.legal_status,
        cr.description,
        cr.required_type,
        cr.is_optional,
        cr.deel_fillable,
        cr.template,
        cr.state,
        cr.is_required_for_payroll,
        cr.is_required_in_30_days,
        cr.is_obsolete,
        cr.exclude_for_global_payroll,
        cr.pages,
        coalesce(cf.file_name, ctf.file_name) as file_name,
        coalesce(cf.created_at, ctf.created_at) as file_created_at,
        coalesce(cf.last_updated_at, ctf.updated_at) as file_updated_at,
        cf.rejection_reason as file_rejection_reason,
        cf.approved_at as file_approved_at,
        cf.status as file_status,
        cf.document_type as file_document_type,
        cf.file_id,
        cf.ai_override_justification,
        cf.ai_validation_result,
        iff(coalesce(cf.created_at, ctf.created_at) is null, false, true) as is_delivered,
        iff(edd.contract_requirement_id is null, false, true) as is_submitted_on_platform

    from
        {{ ref('int_eor_contracts') }} as ec
        left join contract_requirements as cr
            on
                (ec.employment_country = cr.country or cr.country is null)
                and (ec.employment_state_final = cr.state or cr.state is null)
        left join {{ ref('stg_deel_public__contractor_files') }} as cf
            on
                ec.worker_profile_id = cf.profile_id
                and cr.contract_requirement_id = cf.requirement_id
        left join {{ ref('stg_deel_public__contract_files') }} as ctf
            on
                ec.contract_id = ctf.contract_id
                and cr.contract_requirement_id = ctf.contract_requirement_id
        left join {{ ref('stg_deel_public__employee_document_data') }} as edd
            on
                cr.contract_requirement_id = edd.contract_requirement_id
                and ec.worker_profile_id = edd.profile_id
)

select *
from final
