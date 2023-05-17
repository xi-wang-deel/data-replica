{{ config(
    materialized = "table",
    schema = "base",
    tags = ["hourly", "eor"]
) }}

select
    ec.eor_contract_id,
    ec.employee_profile_id,
    cr.contract_requirement_id,
    cr.title,
    cr.country,
    cr.legal_status,
    cr.description,
    cr.type,
    cr.is_optional,
    cr.deel_fillable,
    cr.template,
    cr.state,
    cr.is_required_for_payroll,
    cr.is_required_in_30_days,
    cr.is_obsolete,
    cr.exclude_for_global_payroll,
    cr.pages,
    coalesce(cf.filename, ctf.filename) as file_name,
    coalesce(cf.created_at, ctf.created_at) as file_created_at,
    coalesce(cf.dbt_updated_at,ctf.updated_at) as file_updated_at,
    cf.rejection_reason as file_rejection_reason,
    cf.approved_at as file_approved_at,
    cf.status as file_status,
    cf.document_type as file_document_type,
    cf.file_id,
    iff(coalesce(cf.created_at, ctf.created_at) is null, false, true) as is_delivered,
    iff(edd.contract_requirement_id is null, false, true) as is_submitted_on_platform

from
    {{ ref('base_eor_contracts') }} ec
    left join {{ active_snapshot('contract_requirements_snapshot') }} cr
        on (cr.country = ec.employment_country or cr.country is null)
            and cr.type in ('employee', 'direct_employee')
            and (cr.state = ec.employment_state or cr.state is null)
    left join {{ active_snapshot('contractor_files_snapshot') }} cf
        on cf.profile_id = ec.employee_profile_id
            and cf.requirement_id = cr.contract_requirement_id
    left join {{ active_snapshot('contract_files_snapshot') }} ctf
        on ctf.contract_id = ec.contract_id
            and ctf.contract_requirement_id = cr.contract_requirement_id
    left join {{ ref('stg_deel_public__employee_document_data') }} edd
        on edd.contract_requirement_id = cr.contract_requirement_id
            and edd.profile_id = ec.employee_profile_id
