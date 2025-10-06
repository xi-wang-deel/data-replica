-- int_eor_contract_mapping.sql

{{
 config(
   materialized = 'table',
   schema = 'contracts',
   tags = ['hourly']
 )
}}

with final as (

    select

        -- IDs
        c.contract_id,
        c.contract_oid,
        ec.eor_contract_id,
        emp_c.contract_id as eor_employee_contract_id,
        emp_c.contract_oid as eor_employee_contract_oid,
        c.client_legal_entity_id,
        c.client_profile_id,
        c.contractor_profile_id,
        c.creator_profile_id,
        c.eor_team_id,
        c.hris_profile_id,
        c.team_id,
        emp_c.template_id,
        coalesce(c.job_title_id, emp_c.job_title_id) as job_title_id,
        c.seniority_id,
        c.custom_template_id,
        ec.eor_id,

        -- Strings
        c.admin_dash_link,
        emp_c.admin_dash_link as eor_employee_contract_admin_dash_link,
        c.status,
        emp_c.status as eor_employee_contract_status,
        c.name,
        c.state,
        c.job_title_name,
        c.contract_type,
        c.contract_type_group,
        c.contract_type_main,
        c.first_sign,
        c.currency,
        c.country,
        c.timezone,
        c.invited_client_email,
        emp_c.note,
        c.who_reports,
        coalesce(emp_c.invited_contractor_email, c.invited_contractor_email) as invited_contractor_email,
        c.description,
        c.special_clause,
        c.client_signature,
        emp_c.client_signature as eor_signature_on_ea,
        c.pdf,
        c.attachment,
        emp_c.contractor_signature,
        c.contractor_signature as eor_signature_on_sow,
        emp_c.national_register_number,
        c.termination_notice_days_group,
        c.days_to_start,

        -- Numbers
        c.termination_notice_days,
        c.withholding_tax_percentage,
        c.approves,
        c.time_to_countersign,
        emp_c.time_to_countersign as time_to_countersign_eor_ea,
        c.days_to_start_bucket,

        -- Booleans
        emp_c.is_contractor_invited,
        c.may_have_equity,
        c.is_main_income,
        emp_c.country_specific_check_items_done,
        c.has_required_docs,
        c.is_paid_outside_of_deel,

        -- Dates
        c.completed_at, -- Soon to be deprecated in favor of int_employment_terms fields
        c.completion_date, -- Soon to be deprecated in favor of int_employment_terms fields
        c.effective_date,
        c.initial_effective_date,
        c.signed_completion_date,

        -- Timestamps
        c.client_signed_at,
        emp_c.contractor_signed_at,
        c.contractor_signed_at as eor_signed_sow_at,
        emp_c.client_signed_at as eor_signed_ea_at,
        emp_c.additional_information_reviewed_at,
        c.created_at,
        c.updated_at,

        -- Variant
        c.data

    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        left join {{ ref('stg_deel_public__contract') }} as emp_c
            on
                ec.employee_contract_id = emp_c.contract_id
                and emp_c.contract_type = 'employee'
    where
        c.contract_type = 'eor'

)

select *
from final
