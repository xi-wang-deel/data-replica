-- int_peo_contracts.sql

{{
  config(
    materialized = 'table',
    unique_key = 'deel_contract_id',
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
        c.deel_entity_id
    from {{ ref('stg_deel_peo__peo_clients') }} as c
    qualify row_number() over (partition by c.deel_entity_id order by c.updated_at desc) = 1

),

base_contracts as (
    select
        peo_contracts.id as peo_contract_id,
        peo_contracts.deel_contract_id,
        peo_contracts.deel_address_id,
        peo_contracts.deel_contract_oid,

        -- Fields taken directly from int_contracts
        contract.created_at,
        contract.updated_at,
        contract.start_date,
        contract.activated_at,
        contract.deactivated_at,
        contract.is_active_now as is_active, -- Double-check; Many cases aren't aligning
        contract.worker_first_name as first_name,
        contract.worker_last_name as last_name,
        contract.invited_worker_email,
        contract.country,
        contract.state,
        contract.legal_company_name_clean,
        contract.worker_profile_id as peo_employee_profile_id,
        contract.admin_dash_link,
        contract.status as admin_contract_status,
        contract.job_title_name as job_title,
        contract.organization_id,
        contract.client_legal_entity_id,
        contract.worker_email as employee_email,
        contract.client_signed_at,
        contract.worker_signed_at,
        contract.expected_end_date,
        contract.actual_end_date,
        contract.end_date,
        contract.msa_client_signed_at,
        contract.sign_up_date,
        contract.bank_details_completed_date,
        contract.additional_docs_submitted_date,
        contract.compliance_docs_submitted_date,
        contract.invitation_date,
        contract.compensation_rate,
        contract.compensation_scale,
        contract.compensation_currency,
        contract.compensation_rate_usd,
        contract.annualized_compensation_estimated,
        contract.annualized_compensation_estimated_usd,
        contract.is_hourly_compensation,
        contract.compensation_effective_date,
        contract.first_payment_at,
        contract.last_payment_at,

        contract.state as state_code, -- Redundant. Deprecate? Also, make sure this aligns with HRIS
        contract.termination_end_date,
        contract.is_termination_executed,
        contract.termination_reason,
        contract.termination_description,

        -- Main PEO-Specific Contract Data
        peo_contracts.prism_client_id,
        peo_contracts.prism_employee_id,
        peo_contracts.i9_alien_registration_number,
        peo_contracts.i94_admission_number,
        peo_contracts.i9_foreign_passport_number,
        peo_contracts.i9_passport_issuing_country,
        peo_contracts.citizen_status,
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

        -- For PEO, invited_client_email actually refers to the invited worker email
        emp_profile.created_at as employee_profile_created_at,
        contract.worker_profile_id is not null as is_employee_profile_created,
        peo_contracts.prism_employee_id is not null as is_prism_employee_profile_created,
        peo_contracts.prism_client_id is not null as is_prism_client_profile_created,

        peo_clients.id as peo_client_id,
        peo_clients.client_name, -- Consider re-naming; client_name is the client POC in int_contracts, but the company name in int_peo_contracts
        peo_clients.activated_at as client_activated_at,
        peo_clients.deactivated_at as client_deactivated_at,
        peo_clients.is_active as is_client_active,

        le.created_at as client_legal_entity_created_at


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
        acknowledged_wse_notice_at as employee_acknowledged_wse_notice_at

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
        contract_id,
        status as i9_section2_status,
        representative_first_name as i9_representative_first_name,
        representative_last_name as i9_representative_last_name,
        representative_business_name as i9_representative_business_name,
        updated_at as i9section2_updated_at

    from {{ ref('stg_deel_public__i9_sections_2') }}
),

compliance_documents as (
    select
        base_contracts.deel_contract_id,
        contract_requirements.contract_requirement_id,
        contract_requirements.title,
        contract_requirement_product_types.required_type,
        contract_requirement_product_types.required_type = 'REQUIRED_CAN_SUBMIT_LATER' as is_required_in_30_days,
        contract_requirement_product_types.required_type = 'REQUIRED_NOW' as is_required_immediately,
        submissions.peo_file_submission_id,
        submissions.status,
        submissions.created_at

    from base_contracts
        left join {{ ref('stg_deel_public__contract_requirements') }} as contract_requirements
            on
                (base_contracts.country = contract_requirements.country or base_contracts.country is null)
                and (base_contracts.state = contract_requirements.state or contract_requirements.state is null)
        inner join {{ ref('stg_deel_public__contract_requirement_product_types') }} as contract_requirement_product_types
            on
                contract_requirements.contract_requirement_id = contract_requirement_product_types.contract_requirement_id
                and contract_requirement_product_types.product_type = 'peo_employee'
                and contract_requirement_product_types.required_type in ('REQUIRED_NOW', 'REQUIRED_CAN_SUBMIT_LATER')
        left join {{ ref('stg_deel_peo__peo_file_submissions') }} as submissions
            on
                contract_requirements.contract_requirement_id = submissions.contract_requirement_id
                and base_contracts.deel_contract_id = submissions.deel_contract_id
    where contract_requirements.title not in ('I-9')
),

compliance_documents_agg as (
    select
        deel_contract_id,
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

        iff(has_all_mandatory_compliance_documents_submitted = true, max(created_at), null) as timestamp_all_mandatory_compliance_documents_submitted

    from compliance_documents
    group by 1
),

peo_documents as (
    select
        base_contracts.deel_contract_id,
        count(case when peo_agreements.peo_agreement_type = 'EMPLOYEE_COMMUNICATION_CONSENT' then 1 end)
            as count_employee_communication_consent_completed,
        count_employee_communication_consent_completed > 0 as has_employee_communication_consent_completed,
        count(case when peo_agreements.peo_agreement_type = 'ARBITRATION_AGREEMENT' then 1 end) as count_arbitration_agreement_completed,
        count_arbitration_agreement_completed > 0 as has_arbitration_agreement_completed

    from base_contracts
        left join peo_employees
            on base_contracts.peo_employee_profile_id = peo_employees.deel_employee_profile_id
        left join {{ ref('stg_deel_peo__peo_agreements') }} as peo_agreements
            on peo_employees.id = peo_agreements.employee_profile_id
    group by 1
),

vitally_accounts as (
    select
        accounts.organization_id,
        accounts.is_organization_churned_vitally,
        accounts.poc_profile_id,
        profile.first_name as poc_first_name,
        profile.last_name as poc_last_name,
        profile.email as poc_email,
        profile.phone_number as poc_phone_number

    from
        {{ ref('stg_vitally_deel__accounts') }} as accounts
        left join {{ ref('stg_deel_public__profile') }} as profile
            on accounts.poc_profile_id = profile.profile_id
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

qle_docs as (

    select
        deel_contract_id,
        status,
        created_at
    from {{ ref('stg_deel_peo__peo_file_submissions') }}
    where contract_requirement_id = 14014
    qualify row_number() over (partition by deel_contract_id order by created_at desc) = 1

),

final as (
    select

    -- IDs
        base_contracts.peo_contract_id,
        base_contracts.deel_contract_id,
        base_contracts.deel_address_id,
        base_contracts.deel_contract_oid,
        base_contracts.prism_client_id,
        base_contracts.prism_employee_id,
        base_contracts.peo_employee_profile_id,
        base_contracts.organization_id,
        base_contracts.peo_client_id,
        base_contracts.client_legal_entity_id as peo_client_legal_entity_id,

        -- Strings
        base_contracts.i9_alien_registration_number,
        base_contracts.i94_admission_number,
        base_contracts.i9_foreign_passport_number,
        base_contracts.i9_passport_issuing_country,
        base_contracts.citizen_status,
        base_contracts.fed_file_status,
        base_contracts.employee_status_code,
        base_contracts.employee_type_code,
        base_contracts.benefits_group,
        case
            when base_contracts.compensation_scale = 'annual' then 'Y'
            when base_contracts.compensation_scale = 'hourly' then 'H'
        end as compensation_scale,
        base_contracts.compensation_currency,
        base_contracts.pay_method,
        base_contracts.work_state_file_status,
        base_contracts.home_state_file_status,
        base_contracts.prism_contract_status,
        base_contracts.prism_contract_admin_status,
        base_contracts.job_code,
        base_contracts.gender,
        base_contracts.marital_status,
        base_contracts.work_location_code,
        base_contracts.state_code,
        base_contracts.zip_code,
        base_contracts.address,
        base_contracts.city,
        base_contracts.ssn,
        base_contracts.first_name,
        base_contracts.last_name,
        base_contracts.pay_group,
        base_contracts.country,
        base_contracts.state,
        base_contracts.admin_dash_link,
        base_contracts.admin_contract_status,
        base_contracts.job_title,
        base_contracts.employee_email,
        base_contracts.client_name,

        peo_employees.employee_emergency_contact_phone,
        peo_employees.employee_emergency_contact_name,
        peo_employees.employee_emergency_contact_relationship,
        peo_employees.employee_emergency_contact_email,
        peo_employees.employee_ethnicity,
        peo_employees.employee_disability,
        peo_employees.employee_veteran_status,
        peo_employees.employee_union_status,

        i9sec1.i9_section1_status,
        i9sec2.i9_section2_status,
        coalesce(i9sec2.i9_representative_first_name || ' ' || i9sec2.i9_representative_last_name, i9ri.name) as i9_representative_name,
        i9sec2.i9_representative_business_name,

        onboarding_steps.additional_details_status,
        onboarding_steps.bank_details_status,

        compliance_documents_agg.mandatory_compliance_documents_submitted_vs_required,
        compliance_documents_agg.mandatory_compliance_documents_submitted_vs_required_within_30_days,
        compliance_documents_agg.mandatory_compliance_documents_submitted_vs_required_before_start,
        compliance_documents_agg.required_compliance_documents_titles,
        compliance_documents_agg.submitted_compliance_documents_titles,
        compliance_documents_agg.missing_compliance_documents_titles,
        compliance_documents_agg.missing_compliance_documents_titles_required_before_start,

        base_contracts.legal_company_name_clean,

        vitally_accounts.poc_profile_id,
        vitally_accounts.poc_email,
        vitally_accounts.poc_first_name,
        vitally_accounts.poc_last_name,
        vitally_accounts.poc_phone_number,

        pfua.previous_address,

        base_contracts.invited_worker_email as invited_email,

        qle_docs.status as qle_compliance_doc_status,

        -- Numerics
        base_contracts.compensation_rate,
        base_contracts.compensation_rate_usd,
        base_contracts.annualized_compensation_estimated,
        base_contracts.annualized_compensation_estimated_usd,

        -- Only apply datediff (excluding weekends) if resulting value >= 4 days
        iff(
            {{ datediff_hours_excluding_weekends('base_contracts.created_at::date', 'current_date()') }} / 24 >= 4,
            {{ datediff_hours_excluding_weekends('base_contracts.created_at::date', 'current_date()') }} / 24 - 3,
            0
        ) as days_missed_past_72_sla,

        -- Booleans
        base_contracts.is_hourly_compensation,
        base_contracts.is_employee_profile_created,
        base_contracts.is_prism_employee_profile_created,
        base_contracts.is_prism_client_profile_created,
        base_contracts.is_active,
        base_contracts.is_client_active,
        peo_employees.has_accepted_electronic_consent_fill,
        peo_employees.is_waiting_for_ssn,
        base_contracts.is_termination_executed,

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

        base_contracts.termination_reason,
        base_contracts.termination_description,

        -- Dates
        base_contracts.birth_date,
        base_contracts.start_date,
        base_contracts.orig_hire_date,
        base_contracts.last_hire_date,
        base_contracts.i9_alien_registration_expiration_date,
        base_contracts.prism_active_date,
        base_contracts.termination_end_date,
        base_contracts.compensation_effective_date,

        -- Timestamps
        base_contracts.created_at,
        base_contracts.updated_at,
        base_contracts.employee_profile_created_at,
        base_contracts.activated_at,
        base_contracts.deactivated_at,
        base_contracts.client_activated_at,
        base_contracts.client_deactivated_at,
        base_contracts.client_legal_entity_created_at,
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

        base_contracts.msa_client_signed_at as peo_csa_signed_at,

        base_contracts.sign_up_date as step_sign_up_completed_at,
        base_contracts.bank_details_completed_date as step_bank_details_completed_at,
        base_contracts.additional_docs_submitted_date as step_additional_details_completed_at,
        base_contracts.compliance_docs_submitted_date as step_compliance_documents_completed_at,
        base_contracts.invitation_date as invitation_email_sent_at,
        base_contracts.client_signed_at,
        base_contracts.worker_signed_at,
        base_contracts.expected_end_date,
        base_contracts.actual_end_date,
        base_contracts.end_date,

        le.services_selected_timestamp,
        le.ghq_started_timestamp,
        le.ghq_submitted_timestamp,
        le.ru_started_timestamp,
        le.ru_submitted_timestamp,
        -- TO-DO: Remove coalesce once PEO Payroll logic is fixed (@Joao)
        coalesce(base_contracts.first_payment_at, fp.first_payroll_issued_at) as first_payment_at,
        base_contracts.last_payment_at,

        qle_docs.created_at as qle_compliance_doc_submitted_at,

        case
            when sow.peo_contract_id is not null and (scopes.team_id is not null or scopes.profile_id is not null) then 'custom_template'
            when sow.peo_contract_id is not null then 'deel_template'
            else 'no_template'
        end as job_scope_type

    from
        base_contracts
        left join peo_employees
            on base_contracts.peo_employee_profile_id = peo_employees.deel_employee_profile_id
        left join i9_section1 as i9sec1
            on base_contracts.deel_contract_id = i9sec1.contract_id
        left join i9_section2 as i9sec2
            on base_contracts.deel_contract_id = i9sec2.contract_id
        left join compliance_documents_agg
            on base_contracts.deel_contract_id = compliance_documents_agg.deel_contract_id
        left join qle_docs
            on base_contracts.deel_contract_id = qle_docs.deel_contract_id
        left join peo_documents
            on base_contracts.deel_contract_id = peo_documents.deel_contract_id
        left join {{ ref('base_organization') }} as organization
            on base_contracts.organization_id = organization.organization_id
        left join vitally_accounts
            on organization.organization_id = vitally_accounts.organization_id
        left join {{ ref('int_contract_onboarding_steps') }} as onboarding_steps
            on base_contracts.deel_contract_id = onboarding_steps.contract_id
        left join {{ ref('stg_deel_public__i9_representative_invitations') }} as i9ri
            on base_contracts.deel_contract_id = i9ri.contract_id
        left join peo_fields_updated_at as pfua
            on base_contracts.deel_contract_id = pfua.deel_contract_id
        left join org_first_peo_contract_activity as first_act
            on base_contracts.organization_id = first_act.organization_id
        left join status_timestamps as st
            on base_contracts.deel_contract_id = st.contract_id
        left join sf_opportunities as sfo
            on base_contracts.organization_id = sfo.organization_id
        left join {{ ref('int_legal_entity') }} as le
            on base_contracts.client_legal_entity_id = le.legal_entity_id
        left join first_payroll as fp
            on base_contracts.deel_contract_oid = fp.contract_oid
        left join {{ ref('stg_deel_peo__peo_scope_of_works') }} as sow
            on base_contracts.peo_contract_id = sow.peo_contract_id
        left join {{ ref('stg_deel_public__scopes') }} as scopes
            on sow.scope_id = scopes.scope_of_work_id
)

select *
from final
