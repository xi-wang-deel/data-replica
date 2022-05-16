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
    cr.template,
    cr.state,
    cr.is_required_for_payroll,
    cr.is_required_in_30_days,
    cr.is_obsolete,
    cr.exclude_for_global_payroll,
    cr.pages,
    cf.filename as file_name,
    cf.created_at as file_created_at,
    cf.rejection_reason as file_rejection_reason,
    cf.approved_at as file_approved_at,
    cf.status as file_status,
    cf.document_type as file_document_type,
    cf.file_id,
    iff(cf.created_at is null, false, true) as is_delivered

from
    {{ active_snapshot('eor_contract_snapshot') }} ec
    left join {{ active_snapshot('contract_requirements_snapshot') }} cr
        on (cr.country = ec.employment_country or cr.country is null)
            and cr.type in ('employee', 'direct_employee')
            and (cr.state = ec.employment_state or cr.state is null)
    left join {{ active_snapshot('contractor_files_snapshot') }} cf
        on cf.profile_id = ec.employee_profile_id and cf.requirement_id = cr.contract_requirement_id