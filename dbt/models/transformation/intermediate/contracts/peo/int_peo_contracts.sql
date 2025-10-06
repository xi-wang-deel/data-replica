-- int_peo_contracts.sql

{{
  config(
    materialized = 'table',
    unique_key = 'contract_id',
    schema = 'contracts',
    tags = ['hourly'],
  )
}}

with

peo_clients as (

    select
        c.id,
        c.client_name,
        c.activated_at,
        c.deactivated_at,
        c.is_active,
        c.deel_entity_id,
        c.fed_id_number,
        c.is_new_instance
    from {{ ref('stg_deel_peo__peo_clients') }} as c
    qualify row_number() over (partition by c.deel_entity_id order by c.updated_at desc) = 1

),

first_payroll as (

    select
        e.contract_oid,
        min(coalesce(pc.first_payroll_mark_paid_at, pc.first_payroll_mark_completed_at)) as first_payroll_issued_at
    from {{ ref('stg_deel_employment__employment_payroll_events') }} as epe
        inner join {{ ref('stg_deel_employment__employments') }} as e
            on epe.employment_id = e.employment_id
        inner join {{ ref('int_payroll_calendar_steps_mapped') }} as pc
            on epe.payroll_event_id = pc.payroll_event_id
    where pc.expected_pay_date <= current_date
    group by 1

),

base_contracts as (
    select
        peo_contracts.id as peo_contract_id,
        peo_contracts.deel_address_id,

        -- Fields taken directly from int_contracts
        {{ dbt_utils.star(from=ref('int_contracts'),
            except=['is_healthcare_benefit_offered', 'is_life_benefit_offered', 'is_pension_benefit_offered', 'is_meal_voucher_offered', 'is_fertility_benefit_offered', 'is_mental_health_benefit_offered', 'is_enrolled_to_healthcare_benefit', 'is_enrolled_to_life_benefit',
                'is_enrolled_to_pension_benefit', 'is_enrolled_to_meal_voucher_benefit', 'is_enrolled_to_fertility_benefit', 'is_enrolled_to_mental_health_benefit', 'is_healthcare_benefit_mandatory', 'is_life_benefit_mandatory', 'is_pension_benefit_mandatory', 'is_meal_voucher_benefit_mandatory', 'is_fertility_benefit_mandatory', 'is_mental_health_benefit_mandatory'],
            relation_alias = 'contract') }},

        -- Main PEO-Specific Contract Data
        peo_contracts.prism_client_id,
        peo_contracts.prism_employee_id,
        peo_contracts.i9_alien_registration_number,
        peo_contracts.i94_admission_number,
        peo_contracts.i9_foreign_passport_number,
        peo_contracts.i9_passport_issuing_country,
        peo_contracts.citizen_status,
        case -- Manually mapping text values for now; double-check if these are stored elsewhere
            when peo_contracts.citizen_status = 'Z01' then 'A Citizen of the United States'
            when peo_contracts.citizen_status = 'Z02' then 'A noncitizen national of the United States'
            when peo_contracts.citizen_status = 'Z03' then 'A Lawful permanent resident'
            when
                peo_contracts.citizen_status = 'Z04'
                then 'A noncitizen authorized to work until ' || coalesce(peo_contracts.i9_alien_registration_expiration_date::date::string, '')
        end as citizen_status_text,
        peo_contracts.fed_file_status,
        peo_contracts.employee_status_code,
        peo_contracts.employee_type_code,
        peo_contracts.benefits_group,
        peo_contracts.pay_method,
        peo_contracts.work_state_file_status,
        peo_contracts.home_state_file_status,
        peo_contracts.peo_contract_status as prism_contract_status,
        case
            when prism_contract_status = 'STARTED' then 'PENDING'
            when prism_contract_status = 'UNDERWRITING' then 'UNDERWRITING'
            when prism_contract_status = 'ENDED' then 'ENDED'
            when prism_contract_status = 'ACTIVE' then 'SYNCED'
            when prism_contract_status = 'IN_PROGRESS' then 'SYNCED' -- currently not in use
            when prism_contract_status = 'SYNC_FAILED' then 'FAILED TO SYNC'
        end as prism_contract_admin_status,
        peo_contracts.job_code,
        peo_contracts.gender,
        peo_contracts.marital_status,
        peo_contracts.work_location_code,
        peo_contracts.zip_code,
        peo_contracts.address,
        peo_contracts.city,
        peo_contracts.ssn,
        peo_contracts.pay_group,
        peo_contracts.birth_date,
        peo_contracts.orig_hire_date,
        peo_contracts.last_hire_date,
        peo_contracts.i9_alien_registration_expiration_date,
        peo_contracts.prism_active_date,
        peo_contracts.peo_start_date,
        peo_contracts.is_rehire,

        -- For PEO, invited_client_email actually refers to the invited worker email
        emp_profile.created_at as employee_profile_created_at,
        contract.worker_profile_id is not null as is_employee_profile_created,
        peo_contracts.prism_employee_id is not null as is_prism_employee_profile_created,
        peo_contracts.prism_client_id is not null as is_prism_client_profile_created,

        peo_clients.id as peo_client_id,
        peo_clients.fed_id_number as client_fed_id_number,
        coalesce(peo_clients.client_name, contract.company_name) as peo_company_name,
        peo_clients.activated_at as client_activated_at,
        peo_clients.deactivated_at as client_deactivated_at,
        peo_clients.is_active as is_client_active,
        peo_clients.is_new_instance as is_client_new_instance,

        le.created_at as client_legal_entity_created_at,

        -- TO-DO: Remove coalesce once PEO Payroll logic is fixed (@Joao)
        coalesce(contract.first_payment_at, fp.first_payroll_issued_at) as peo_first_payment_at


    from
        {{ ref('stg_deel_peo__peo_contracts') }} as peo_contracts
        inner join {{ ref('int_contracts') }} as contract
            on peo_contracts.deel_contract_id = contract.contract_id
        left join {{ ref('stg_deel_public__profile') }} as emp_profile
            on contract.worker_profile_id = emp_profile.profile_id
        left join peo_clients
            on contract.client_legal_entity_id = peo_clients.deel_entity_id
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on peo_clients.deel_entity_id = le.legal_entity_id
        left join first_payroll as fp
            on peo_contracts.deel_contract_oid = fp.contract_oid
),

peo_employees as (
    select
        id,
        deel_employee_profile_id,
        emergency_contact_phone as employee_emergency_contact_phone,
        emergency_contact_name as employee_emergency_contact_name,
        emergency_contact_relationship as employee_emergency_contact_relationship,
        emergency_contact_email as employee_emergency_contact_email,
        ethnicity as employee_ethnicity,
        disability as employee_disability,
        veteran_status as employee_veteran_status,
        union_status as employee_union_status,
        coalesce(has_accepted_electronic_consent_fill, false) as has_accepted_electronic_consent_fill,
        coalesce(is_waiting_for_ssn, false) as is_waiting_for_ssn,
        accepted_electronic_consent_fill_at as employee_accepted_electronic_consent_fill_at,
        acknowledged_wse_notice_at as employee_acknowledged_wse_notice_at,
        is_payment_in_checks

    from {{ ref('stg_deel_peo__peo_employee_profiles') }}
),

i9_section1 as (
    select
        contract_id,
        status as i9_section1_status,
        approved_at as i9_section_1_approved_at,
        rejected_at as i9_section_1_rejected_at

    from {{ ref('stg_deel_public__i9_sections_1') }}
),

i9_section2 as (
    select
        id,
        contract_id,
        status as i9_section2_status,
        representative_first_name as i9_representative_first_name,
        representative_last_name as i9_representative_last_name,
        representative_business_name as i9_representative_business_name,
        updated_at as i9section2_updated_at

    from {{ ref('stg_deel_public__i9_sections_2') }}
),

i9_documents as (

    select
        i9_section2_id,
        document_name,
        document_number,
        issuing_authority,
        expiration_date,
        document_type_code,
        document_category,
        row_number() over (partition by i9_section2_id order by i9_document_id) as rn
    from {{ ref('stg_deel_public__i9_documents') }}

),

compliance_documents_agg as (
    select
        contract_id,
        count(case when contract_requirement_id is not null then 1 end) as count_mandatory_compliance_documents,
        count(case when peo_file_submission_id is not null then 1 end) as count_submitted_mandatory_compliance_documents,
        count(case when contract_requirement_id is not null and is_required_in_30_days = true then 1 end)
            as count_mandatory_compliance_documents_required_within_30_days,
        count(case when peo_file_submission_id is not null and is_required_in_30_days = true then 1 end)
            as count_submitted_mandatory_compliance_documents_required_within_30_days,
        count(case when contract_requirement_id is not null and is_required_immediately = true then 1 end)
            as count_mandatory_compliance_documents_required_before_start,
        count(case when peo_file_submission_id is not null and is_required_immediately = true then 1 end)
            as count_submitted_mandatory_compliance_documents_required_before_start,

        count(case when title = 'W-4' and peo_file_submission_id is not null then 1 end)::boolean as has_w4_submitted,

        count_submitted_mandatory_compliance_documents
        || '/'
        || count_mandatory_compliance_documents as mandatory_compliance_documents_submitted_vs_required,
        count_submitted_mandatory_compliance_documents = count_mandatory_compliance_documents as has_all_mandatory_compliance_documents_submitted,

        count_submitted_mandatory_compliance_documents_required_within_30_days
        || '/'
        || count_mandatory_compliance_documents_required_within_30_days as mandatory_compliance_documents_submitted_vs_required_within_30_days,
        count_submitted_mandatory_compliance_documents_required_within_30_days
        = count_mandatory_compliance_documents_required_within_30_days as has_all_mandatory_compliance_documents_required_within_30_days,

        count_submitted_mandatory_compliance_documents_required_before_start
        || '/'
        || count_mandatory_compliance_documents_required_before_start as mandatory_compliance_documents_submitted_vs_required_before_start,
        count_submitted_mandatory_compliance_documents_required_before_start
        = count_mandatory_compliance_documents_required_before_start as has_all_mandatory_compliance_documents_required_before_start,

        listagg(case when contract_requirement_id is not null then title end, ', ') within group (order by title)
            as required_compliance_documents_titles,
        listagg(case when peo_file_submission_id is not null then title end, ', ') within group (order by title)
            as submitted_compliance_documents_titles,
        listagg(case when peo_file_submission_id is null and contract_requirement_id is not null then title end, ', ') within group (order by title)
            as missing_compliance_documents_titles,
        listagg(
            case when peo_file_submission_id is null and contract_requirement_id is not null and is_required_immediately = true then title end, ', '
        ) within group (order by title)
            as missing_compliance_documents_titles_required_before_start,

        iff(has_all_mandatory_compliance_documents_submitted = true, max(submitted_at), null)
            as timestamp_all_mandatory_compliance_documents_submitted

    from {{ ref('int_peo_compliance_document_submissions') }}
    where
        required_type in ('REQUIRED_NOW', 'REQUIRED_CAN_SUBMIT_LATER')
        and title not in ('I-9')
    group by 1
),

peo_documents as (
    select
        base_contracts.contract_id,
        count(case when peo_agreements.peo_agreement_type = 'EMPLOYEE_COMMUNICATION_CONSENT' then 1 end)
            as count_employee_communication_consent_completed,
        count_employee_communication_consent_completed > 0 as has_employee_communication_consent_completed,
        count(case when peo_agreements.peo_agreement_type = 'ARBITRATION_AGREEMENT' then 1 end) as count_arbitration_agreement_completed,
        count_arbitration_agreement_completed > 0 as has_arbitration_agreement_completed

    from base_contracts
        left join peo_employees
            on base_contracts.worker_profile_id = peo_employees.deel_employee_profile_id
        left join {{ ref('stg_deel_peo__peo_agreements') }} as peo_agreements
            on peo_employees.id = peo_agreements.employee_profile_id
    group by 1
),

peo_contract_history as (

    select
        deel_contract_id,
        peo_contract_status,
        address,
        dbt_updated_at,
        lag(address) over (partition by deel_contract_id order by dbt_updated_at) as previous_address,
        last_value(address) over (partition by deel_contract_id order by dbt_updated_at) as current_address,
        lag(peo_contract_status) over (partition by deel_contract_id order by dbt_updated_at) as previous_status
    from {{ ref('deel_peo__peo_contracts_snapshot') }}

),

peo_fields_updated_at as (

    select
        deel_contract_id,
        max_by(
            previous_address,
            case when address = current_address and (previous_address != address or previous_address is null) then dbt_updated_at end
        ) as previous_address,
        max(case when address = current_address and (previous_address != address or previous_address is null) then dbt_updated_at end)
            as address_updated_at,
        min(case when peo_contract_status = 'STARTED' and (previous_status != 'STARTED' or previous_status is null) then dbt_updated_at end)
            as prism_contract_status_started_at
    from peo_contract_history
    group by 1

),

org_first_peo_contract_activity as (
    select
        organization_id,
        min(created_at) as org_first_peo_contract_created_at
    from base_contracts
    group by 1
),

status_timestamps as (
    select
        contract_id,
        min(case when status = 'onboarding' then status_updated_at end) as status_onboarding_at,
        min(case when status = 'in_progress' then status_updated_at end) as status_in_progress_at,
        min(case when status = 'waiting_for_employee_sign' then status_updated_at end) as status_waiting_for_employee_sign_at,
        min(case when status = 'onboarded' then status_updated_at end) as status_onboarded_at,
        min(case when status = 'under_review' then status_updated_at end) as status_under_review_at,
        min(case when status = 'user_cancelled' then status_updated_at end) as status_user_cancelled_at,
        min(case when status = 'waiting_for_contractor_sign' then status_updated_at end) as status_waiting_for_contractor_sign_at,
        min(case when status = 'completed' then status_updated_at end) as status_completed_at
    from {{ ref('int_contract_statuses_history') }}
    group by 1
),

sf_opportunities as (

    select
        a.organization_id,
        o.opportunity_close_date
    from {{ ref('stg_salesforce_deel__accounts') }} as a
        left join {{ ref('int_salesforce_opportunities') }} as o
            on a.account_id = o.account_id
    where
        o.opportunity_type = 'New Business'
        and o.is_won
        and o.product_code_list ilike '%peo%'
    -- Should already be unique, but add a qualify statement to enforce uniqueness
    qualify row_number() over (partition by a.organization_id order by o.opportunity_close_date) = 1
),

qle_docs as (

    select
        deel_contract_id,
        status,
        created_at
    from {{ ref('stg_deel_peo__peo_file_submissions') }}
    where contract_requirement_id = 14014
    qualify row_number() over (partition by deel_contract_id order by created_at desc) = 1

),

work_locations as (

    select
        pwl.client_id,
        pwl.prism_client_work_location_id,
        ewl.name as work_location_name,
        ewl.created_at as work_location_created_at
    from {{ ref('stg_deel_peo__peo_work_locations') }} as pwl
        left join {{ ref('stg_deel_public__entity_work_locations') }} as ewl
            on pwl.deel_entity_work_location_id = ewl.public_id
    qualify row_number() over (partition by pwl.client_id, pwl.prism_client_work_location_id order by ewl.created_at desc) = 1

),

legal_entity_hrx as (

    select
        legal_entity_id,
        assigned_user_id as peo_hrx_manager_user_id,
        assigned_full_name as peo_hrx_manager_full_name,
        assigned_email as peo_hrx_manager_email
    from {{ ref('int_entity_assignments_activity') }}
    where
        is_current_state = true
        and assigned_role = 'HRX PEO'
        and entity_assignment_type = 'PEO'

),

final as (
    select

        base_contracts.*,

        case
            when base_contracts.compensation_scale = 'annual' then 'Y'
            when base_contracts.compensation_scale = 'hourly' then 'H'
        end as compensation_scale_y_or_h,

        peo_employees.employee_emergency_contact_phone,
        peo_employees.employee_emergency_contact_name,
        peo_employees.employee_emergency_contact_relationship,
        peo_employees.employee_emergency_contact_email,
        peo_employees.employee_ethnicity,
        peo_employees.employee_disability,
        peo_employees.employee_veteran_status,
        peo_employees.employee_union_status,
        peo_employees.is_payment_in_checks,

        i9sec1.i9_section1_status,
        i9sec2.i9_section2_status,
        coalesce(i9sec2.i9_representative_first_name || ' ' || i9sec2.i9_representative_last_name, i9ri.name) as i9_representative_name,
        i9sec2.i9_representative_business_name,

        i9_docs_1.document_name as i9_document_1_document_name,
        i9_docs_1.document_number as i9_document_1_document_number,
        i9_docs_1.issuing_authority as i9_document_1_issuing_authority,
        i9_docs_1.expiration_date as i9_document_1_expiration_date,
        i9_docs_1.document_type_code as i9_document_1_document_type_code,
        i9_docs_1.document_category as i9_document_1_document_category,

        i9_docs_2.document_name as i9_document_2_document_name,
        i9_docs_2.document_number as i9_document_2_document_number,
        i9_docs_2.issuing_authority as i9_document_2_issuing_authority,
        i9_docs_2.expiration_date as i9_document_2_expiration_date,
        i9_docs_2.document_type_code as i9_document_2_document_type_code,
        i9_docs_2.document_category as i9_document_2_document_category,

        i9_docs_3.document_name as i9_document_3_document_name,
        i9_docs_3.document_number as i9_document_3_document_number,
        i9_docs_3.issuing_authority as i9_document_3_issuing_authority,
        i9_docs_3.expiration_date as i9_document_3_expiration_date,
        i9_docs_3.document_type_code as i9_document_3_document_type_code,
        i9_docs_3.document_category as i9_document_3_document_category,

        onboarding_steps.additional_details_status,
        onboarding_steps.bank_details_status,

        compliance_documents_agg.mandatory_compliance_documents_submitted_vs_required,
        compliance_documents_agg.mandatory_compliance_documents_submitted_vs_required_within_30_days,
        compliance_documents_agg.mandatory_compliance_documents_submitted_vs_required_before_start,
        compliance_documents_agg.required_compliance_documents_titles,
        compliance_documents_agg.submitted_compliance_documents_titles,
        compliance_documents_agg.missing_compliance_documents_titles,
        compliance_documents_agg.missing_compliance_documents_titles_required_before_start,

        pfua.previous_address,

        qle_docs.status as qle_compliance_doc_status,

        -- Only apply datediff (excluding weekends) if resulting value >= 4 days
        iff(
            {{ datediff_hours_excluding_weekends('base_contracts.created_at::date', 'current_date()') }} / 24 >= 4,
            {{ datediff_hours_excluding_weekends('base_contracts.created_at::date', 'current_date()') }} / 24 - 3,
            0
        ) as days_missed_past_72_sla,

        -- Booleans
        peo_employees.has_accepted_electronic_consent_fill,
        peo_employees.is_waiting_for_ssn,

        base_contracts.invited_worker_email is not null as is_employee_invited_to_deel,
        iff(onboarding_steps.additional_details_status = 'done', true, false) as has_additional_details_submitted,
        iff(onboarding_steps.bank_details_status = 'done', true, false) as has_bank_details_submitted,

        compliance_documents_agg.has_all_mandatory_compliance_documents_submitted,
        compliance_documents_agg.has_all_mandatory_compliance_documents_required_within_30_days,
        compliance_documents_agg.has_all_mandatory_compliance_documents_required_before_start,
        compliance_documents_agg.has_w4_submitted,

        iff(i9sec1.i9_section1_status in ('submitted', 'approved'), true, false) as has_i9_section1_submitted,
        iff(i9ri.representative_invitation_id is not null, true, false) as has_i9_section2_representative_elected,
        iff(i9sec2.i9_section2_status in ('submitted', 'approved'), true, false) as has_i9_section2_submitted_by_representative,

        iff(peo_employees.employee_acknowledged_wse_notice_at is not null, true, false) as has_wse_notice_of_peo_relationship,
        peo_documents.has_arbitration_agreement_completed,
        peo_documents.has_employee_communication_consent_completed,

        coalesce(base_contracts.created_at = first_act.org_first_peo_contract_created_at, false) as is_org_first_peo_contract_created,

        qle_docs.deel_contract_id is not null as is_qle_compliance_doc_submitted,
        peo_terminations.is_sensitive,

        -- Timestamp
        i9sec1.i9_section_1_approved_at,
        i9sec1.i9_section_1_rejected_at,
        pfua.address_updated_at,
        pfua.prism_contract_status_started_at,
        first_act.org_first_peo_contract_created_at,

        peo_employees.employee_accepted_electronic_consent_fill_at,
        peo_employees.employee_acknowledged_wse_notice_at,

        i9sec2.i9section2_updated_at,

        compliance_documents_agg.timestamp_all_mandatory_compliance_documents_submitted,

        st.status_onboarding_at,
        st.status_in_progress_at,
        st.status_waiting_for_employee_sign_at,
        st.status_onboarded_at,
        st.status_under_review_at,
        st.status_user_cancelled_at,
        st.status_waiting_for_contractor_sign_at,
        st.status_completed_at,

        sfo.opportunity_close_date as client_salesforce_opportunity_close_date,

        le.services_selected_timestamp,
        le.ghq_started_timestamp,
        le.ghq_submitted_timestamp,
        le.ru_started_timestamp,

        qle_docs.created_at as qle_compliance_doc_submitted_at,

        case
            when sow.peo_contract_id is not null and (scopes.team_id is not null or scopes.profile_id is not null) then 'custom_template'
            when sow.peo_contract_id is not null then 'deel_template'
            else 'no_template'
        end as job_scope_type,
        scopes.title as peo_job_title,
        scopes.content as scope,

        wl.work_location_name,
        wl.work_location_created_at,

        hrx.peo_hrx_manager_user_id,
        hrx.peo_hrx_manager_full_name,
        hrx.peo_hrx_manager_email

    from
        base_contracts
        left join peo_employees
            on base_contracts.worker_profile_id = peo_employees.deel_employee_profile_id
        left join i9_section1 as i9sec1
            on base_contracts.contract_id = i9sec1.contract_id
        left join i9_section2 as i9sec2
            on base_contracts.contract_id = i9sec2.contract_id
        left join i9_documents as i9_docs_1
            on
                i9sec2.id = i9_docs_1.i9_section2_id
                and i9_docs_1.rn = 1
        left join i9_documents as i9_docs_2
            on
                i9sec2.id = i9_docs_2.i9_section2_id
                and i9_docs_2.rn = 2
        left join i9_documents as i9_docs_3
            on
                i9sec2.id = i9_docs_3.i9_section2_id
                and i9_docs_3.rn = 3
        left join compliance_documents_agg
            on base_contracts.contract_id = compliance_documents_agg.contract_id
        left join qle_docs
            on base_contracts.contract_id = qle_docs.deel_contract_id
        left join peo_documents
            on base_contracts.contract_id = peo_documents.contract_id
        left join {{ ref('base_organization') }} as organization
            on base_contracts.organization_id = organization.organization_id
        left join {{ ref('int_contract_onboarding_steps') }} as onboarding_steps
            on base_contracts.contract_id = onboarding_steps.contract_id
        left join {{ ref('stg_deel_public__i9_representative_invitations') }} as i9ri
            on base_contracts.contract_id = i9ri.contract_id
        left join peo_fields_updated_at as pfua
            on base_contracts.contract_id = pfua.deel_contract_id
        left join org_first_peo_contract_activity as first_act
            on base_contracts.organization_id = first_act.organization_id
        left join status_timestamps as st
            on base_contracts.contract_id = st.contract_id
        left join sf_opportunities as sfo
            on base_contracts.organization_id = sfo.organization_id
        left join work_locations as wl
            on
                base_contracts.peo_client_id = wl.client_id
                and base_contracts.work_location_code = wl.prism_client_work_location_id
        left join {{ ref('int_legal_entity') }} as le
            on base_contracts.client_legal_entity_id = le.legal_entity_id
        left join {{ ref('stg_deel_peo__peo_scope_of_works') }} as sow
            on base_contracts.peo_contract_id = sow.peo_contract_id
        left join {{ ref('stg_deel_public__scopes') }} as scopes
            on sow.scope_id = scopes.scope_of_work_id
        left join {{ ref('stg_deel_peo__peo_employee_terminations') }} as peo_terminations
            on base_contracts.peo_contract_id = peo_terminations.peo_contract_id
        left join legal_entity_hrx as hrx
            on base_contracts.client_legal_entity_id = hrx.legal_entity_id

)

select *
from final
