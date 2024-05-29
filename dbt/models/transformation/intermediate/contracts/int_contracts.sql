-- int_contracts

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
) }}

with contracts as (

    select

        -- IDs
        c.contract_id,
        c.contract_oid,
        null as eor_contract_id,
        null as eor_employee_contract_id,
        null as eor_employee_contract_oid,
        c.contract_id as employee_contract_id, -- Temporary field for joining
        c.client_legal_entity_id,
        c.client_profile_id,
        c.contractor_profile_id,
        c.creator_profile_id,
        c.eor_team_id,
        c.hris_profile_id,
        c.team_id,
        c.template_id,
        c.job_title_id,
        c.seniority_id,
        c.custom_template_id,

        -- Strings
        c.admin_dash_link,
        null as eor_employee_contract_admin_dash_link,
        c.status,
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
        c.note,
        c.who_reports,
        c.invited_contractor_email,
        c.description,
        c.special_clause,
        c.client_signature,
        null as eor_signature_on_ea,
        c.pdf,
        c.attachment,
        c.contractor_signature,
        null as eor_signature_on_sow,
        c.national_register_number,
        c.termination_notice_days_group,
        c.days_to_start,

        -- Numbers
        c.termination_notice_days,
        c.withholding_tax_percentage,
        c.approves,
        c.time_to_countersign,
        null as time_to_countersign_eor_ea,
        c.days_to_start_bucket,

        -- Booleans
        c.is_contractor_invited,
        c.may_have_equity,
        c.is_main_income,
        c.country_specific_check_items_done,
        c.has_required_docs,
        c.is_paid_outside_of_deel,

        -- Dates
        c.completed_at,
        c.completion_date,
        c.effective_date,
        c.initial_effective_date,
        c.signed_completion_date,

        -- Timestamps
        c.client_signed_at,
        c.contractor_signed_at,
        null as eor_signed_sow_at,
        null as eor_signed_ea_at,
        c.additional_information_reviewed_at,
        c.created_at,
        c.updated_at

    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('int_eor_contract_mapping') }} as eor
            on c.contract_id = eor.contract_id
    where eor.contract_id is null

    union all

    select

        -- IDs
        contract_id,
        contract_oid,
        eor_contract_id,
        eor_employee_contract_id,
        eor_employee_contract_oid,
        eor_employee_contract_id as employee_contract_id, -- Temporary field for joining
        client_legal_entity_id,
        client_profile_id,
        contractor_profile_id,
        creator_profile_id,
        eor_team_id,
        hris_profile_id,
        team_id,
        template_id,
        job_title_id,
        seniority_id,
        custom_template_id,

        -- Strings
        admin_dash_link,
        eor_employee_contract_admin_dash_link,
        status,
        name,
        state,
        job_title_name,
        contract_type,
        contract_type_group,
        contract_type_main,
        first_sign,
        currency,
        country,
        timezone,
        invited_client_email,
        note,
        who_reports,
        invited_contractor_email,
        description,
        special_clause,
        client_signature,
        eor_signature_on_ea,
        pdf,
        attachment,
        contractor_signature,
        eor_signature_on_sow,
        national_register_number,
        termination_notice_days_group,
        days_to_start,

        -- Numbers
        termination_notice_days,
        withholding_tax_percentage,
        approves,
        time_to_countersign,
        time_to_countersign_eor_ea,
        days_to_start_bucket,

        -- Booleans
        is_contractor_invited,
        may_have_equity,
        is_main_income,
        country_specific_check_items_done,
        has_required_docs,
        is_paid_outside_of_deel,

        -- Dates
        completed_at,
        completion_date,
        effective_date,
        initial_effective_date,
        signed_completion_date,

        -- Timestamps
        client_signed_at,
        contractor_signed_at,
        eor_signed_sow_at,
        eor_signed_ea_at,
        additional_information_reviewed_at,
        created_at,
        updated_at

    from {{ ref('int_eor_contract_mapping') }}

),

business_unit_contract_mapping as (
    select distinct
        contract_type_main,
        business_unit
    from {{ ref('business_unit_contract_mapping') }}
),

-- Todo: deprecate this cte, these columns are not used anywhere in dbt or in looker
contract_first_version as (
    select
        contract_id,
        effective_date as start_date_on_creation,
        completion_date as end_date_on_creation
    from {{ ref('contract_snapshot') }}
    qualify row_number() over (partition by contract_id order by dbt_valid_from asc) = 1
),

tags as (
    select
        entity_tags.contract_id,
        array_agg(public_tags.name) as current_tags
    from {{ ref('stg_deel_public__entity_tags') }} as entity_tags
        left join {{ ref('stg_deel_public__tags') }} as public_tags on entity_tags.tag_id = public_tags.id
    where entity_tags.contract_id is not null
    group by 1
),

payg_work_submitted as (
    select distinct contract_id
    from
        {{ ref('int_hourly_report') }}
    where
        date_trunc(month, reported_at) >= date_trunc(month, current_date)
        and status not in ('new', 'not_payable', 'declined')
        and type not in ('deduction', 'time_off')
),

first_revenue as (
    select
        contract_id,
        min(revenue_date) as first_revenue_date

    from
        {{ ref('fact_revenues_base') }}
    where
        revenue_in_usd > 0
    group by 1
),

-- this is the timestamp of the last invitation sent by the creator of the ic contract (i.e. client or contractor)
-- to the other signing party (i.e. client or contractor)
invitation_sent_at as (
    select
        contract_id,

        -- taking the last invitation in case of multiple invitations sent
        max(case
            when invited_contractor_email is not null
                then created_at
        end) as contractor_invited_at,
        max(case
            when invited_client_email is not null
                then created_at
        end) as client_invited_at

    from {{ ref('int_contract_action_events') }}

    -- INVITE_CONTRACT can refer both to the invitation sent to the contractor or the invitation sent to the client
    where event_action = 'INVITE_CONTRACTOR'
    group by 1
),

premium_contracts as (
    -- removing duplicates (there should not be any with the below filters in place,
    -- but adding anyway to ensure the DAG will not fail (fact_contracts has a test on unique contract_id))
    select distinct contract_id

    -- taking from Guarantees rather than guarantees_snapshot rather than deel_premium
    -- because otherwise it creates a circular logic and it does not compile
    from {{ ref('stg_deel_public__guarantees') }}

    -- filters indicating Premium contracts
    where eligible = 'TRUE' and assessment = 'APPROVED' and plan is not null
),

ic_paid_work_last_complete_month as (
    select
        fact_hourly_report.contract_id,
        sum(fact_hourly_report.total_usd) as ic_paid_work_last_complete_month

    from {{ ref('int_hourly_report') }} as fact_hourly_report
        left join contracts as contracts
            on fact_hourly_report.contract_id = contracts.contract_id

    where
        1 = 1
        -- filtering for IC contracts only
        and contracts.contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks', 'payg_milestones')
        -- filtering for work submissions for fixed, payg fixed, payg task and milestone contracts
        and fact_hourly_report.type in ('work', 'task', 'milestone')
        -- filtering for work submitted in the last completed month
        and fact_hourly_report.created_at between add_months(date_trunc('month', current_date()), -1) and date_trunc('month', current_date())
        -- that has been paid
        and fact_hourly_report.status = 'paid'
    group by
        1
),

w9_required_contracts as (
    select
        contract_id,
        true as is_w9_tax_form_required,
        has_w9_tax_form_uploaded
    from {{ ref('int_w9_required_profiles') }}
),

has_benefit_flag as (
    select distinct
        contract.contract_id,
        coalesce(eor_healthcare.contract_id is not null, false) as has_benefits
    from
        {{ ref('stg_deel_public__contract') }} as contract
        left join {{ ref('base_eor_healthcare_events') }} as eor_healthcare
            on contract.contract_id = eor_healthcare.contract_id
),

was_mass_upload_contract_flag as (
    select distinct
        contract.contract_id,
        coalesce(import_jobs.contract_id is not null, false) as was_in_mass_upload
    from
        {{ ref('stg_deel_public__contract') }} as contract
        left join {{ ref('stg_deel_public__spreadsheet_import_jobs') }} as import_jobs
            on contract.contract_id = import_jobs.contract_id
),

has_background_check as (
    select distinct
        contract.contract_oid,
        coalesce(background_checks.contract_oid is not null, false) as has_background_check
    from
        {{ ref('stg_deel_public__contract') }} as contract
        left join {{ ref('stg_deel_public__background_checks') }} as background_checks
            on contract.contract_oid = background_checks.contract_oid
),

salesforce_owner as (
    select
        account_owner_id,
        try_to_numeric(organization_id) as organization_id
    from {{ ref('stg_salesforce_deel__accounts') }}
    qualify row_number() over (partition by try_to_numeric(organization_id) order by account_created_at desc) = 1
),

hris_profile_dimensions as (
    select
        hris_profile_id,
        primary_contract_id,
        hiring_status as people_list_status
    from {{ ref('stg_deel_public__hris_profile_static') }}
),

contract_po_number as (
    select
        ccf.contract_id,
        max_by(ccf.value, ccf.created_at) as contract_po_number
    from {{ ref('stg_deel_public__contract_custom_fields') }} as ccf
        left join {{ ref('stg_deel_public__custom_fields') }} as cf on ccf.custom_field_id = cf.custom_field_id
    where cf.name = 'Purchase Order Number'
    group by 1
),

latest_hourly_report as (
    select
        contract_id,
        max(type) as latest_hourly_report_type,
        max(status) as latest_hourly_report_status,
        max(reported_at) as latest_hourly_report_reported_at
    from {{ ref('int_hourly_report') }}
    group by 1
),

cdd1_screenings as (
    select
        organization_id,
        status as cdd1_status,
        created_at as cdd1_created_at,
        updated_at as cdd1_updated_at,
        row_number() over (partition by organization_id order by created_at asc) as cdd1_screening_number_per_organization,
        case when cdd1_screening_number_per_organization > 1 then date_trunc(day, created_at)::date end as cdd1_date_of_screening
    from {{ ref('stg_deel_public__cdd1_screenings') }}
),

cdd2_screenings as (
    select
        organization_id,
        status as cdd2_status,
        created_at as cdd2_created_at,
        updated_at as cdd2_updated_at
    from {{ ref('stg_deel_public__cdd2_screenings') }}
    where is_active
),

last_status_change as (
    select
        contract_id,
        max(status_updated_at) as last_status_updated_at
    from {{ ref('int_contract_statuses_history') }}
    group by 1
),

-- Note: There is no need to have an additional CTE if there are no aggregations
start_date_buffer as (
    select
        country_code,
        start_date_buffer
    from {{ ref('dim_eor_country_data') }}
    where start_date_buffer is not null
    qualify row_number() over (partition by country_code order by start_date_buffer desc) = 1
),

contracts_w_misclassification_signal as (
    select
        contract_id,
        max(created_at) as latest_misclassification_signal_created_at
    from {{ ref('stg_deel_public__misclassification_signals') }}
    group by 1
),

contract_addons as (
    select
        contract_id,
        product_type,
        is_active
    from {{ ref('int_contract_addon_activation_dates') }}
    qualify row_number() over (partition by contract_id order by activated_at desc) = 1
),

provided_equipments as (
    select
        contract_id,
        max(is_provided_equipment_active) as is_provided_equipment_active
    from {{ ref('int_provided_equipments') }}
    group by 1
),

last_contract_per_worker as (
    select
        c.contract_id,
        iff(row_number() over (partition by wp.profile_id order by c.created_at desc) = 1, true, false) as is_latest_contract_for_worker
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('int_worker_profile_to_contract_mapping') }} as wp
            on c.contract_id = wp.contract_id
),

abandoned_ic_contracts as (
    select
        contract_id,
        max(issued_at) as last_issued_at
    from {{ ref('base_invoices') }}
    where
        status = 'paid'
        and is_parent_invoice = false
    group by all
    having last_issued_at < dateadd(month, -4, current_date)
),

contract_payments as (
    select
        contract_id,
        payment_cycle_status,
        new_or_renewal_payment,
        paid_work_last_complete_month_amount_usd,
        latest_hourly_report_type,
        latest_hourly_report_status,
        latest_hourly_report_reported_at,
        first_payment_at,
        last_payment_at,
        next_payment_due_at
    from {{ ref('int_contract_payment_aggregates') }}
),

embedded_contracts as (
    select
        payroll_legal_entity_id,
        has_embedded_payroll_enabled
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where
        is_latest_payroll_setting = true
        and experience_type = 'GP'
),

final as (
    select
        -- IDs
        contracts.contract_id,
        contracts.contract_oid,
        contracts.eor_contract_id,
        contracts.eor_employee_contract_id,
        contracts.eor_employee_contract_oid,
        contracts.creator_profile_id,
        contracts.hris_profile_id,
        coalesce(base_team.organization_id, employee_org.organization_id) as organization_id,
        contracts.client_legal_entity_id,
        coalesce(contracts.team_id, employee_org.team_id) as team_id,
        contracts.eor_team_id,
        coalesce(eor_contracts.employee_profile_id, eor_emp_contracts.employee_profile_id) as employee_profile_id,
        contracts.job_title_id,
        contracts.seniority_id,
        contracts.template_id,
        contracts.custom_template_id,
        contracts.national_register_number,

        -- Strings
        contracts.admin_dash_link,
        contracts.eor_employee_contract_admin_dash_link,
        contracts.name,
        contracts.job_title_name,
        seniority.seniority_name as seniority_name,
        coalesce(bucm.business_unit, 'no_business_unit_attributed') as business_unit,
        contracts.contract_type_main,
        contracts.contract_type_group,
        contracts.contract_type,
        contracts.status,
        coalesce(et.compensation_currency, contracts.currency) as compensation_currency, ----coalesce for missing contracts in employment_terms
        et.compensation_scale,
        coalesce(et.payment_cycle_scale, work_statments.cycle_scale) as payment_cycle_scale, --coalesce for missing contracts in employment_terms
        contracts.state,
        contracts.country,
        contracts.timezone,
        contracts.who_reports,
        contracts.invited_contractor_email,
        coalesce(cs_employee.invited_contractor_email, contracts.invited_contractor_email) as invited_employee_or_contractor_email,
        contracts.note,
        contracts.description,
        contracts.special_clause,
        contracts.pdf,
        contracts.attachment,
        contracts.contractor_signature,
        contracts.eor_signature_on_sow,
        contracts.days_to_start_bucket,
        contracts.termination_notice_days_group,
        hpd.people_list_status,
        tags.current_tags,
        i9_sections_1.status as i9_sections_1_status,
        i9_sections_2.status as i9_sections_2_status,
        contract_payments.new_or_renewal_payment,
        contract_payments.payment_cycle_status,
        case
            when datediff('day', contracts.created_at, current_date()) > 30 then ' 30 days +'
            else to_char(contracts.created_at, 'yyyy-mm-dd')
        end as created_date_category,
        po_number.contract_po_number,
        ho.hiring_objective,
        ho.hiring_objective_details,

        -- Numbers
        contracts.time_to_countersign,
        contracts.time_to_countersign_eor_ea,
        contracts.days_to_start,
        contracts.termination_notice_days,
        contracts.withholding_tax_percentage,
        contracts.approves,
        seniority.seniority_level,
        et.compensation_rate,
        et.compensation_rate_usd,
        et.annualized_compensation_estimated,
        et.annualized_compensation_estimated_usd,

        -- Booleans
        contracts.is_main_income,
        lcpw.is_latest_contract_for_worker,
        contracts.has_required_docs,
        contracts.country_specific_check_items_done,
        contracts.is_paid_outside_of_deel,
        activation_dates.is_active_now, -- this includes internal eors as well
        iff(contracts.invited_contractor_email is not null, 1, 0) as is_contractor_invited,
        premium_contracts.contract_id is not null as is_premium,
        coalesce(eor_contracts.has_work_visa, eor_emp_contracts.has_work_visa) as has_work_visa,
        coalesce(sub.contract_oid is not null, false) as has_mobility_management_fee_subscription,
        coalesce(has_benefit_flag.has_benefits, false) as has_benefits,
        coalesce(was_mass_upload.was_in_mass_upload, false) as was_in_mass_upload,
        coalesce(has_background_check.has_background_check, false) as has_background_check,
        ws_pending.contract_id is not null as has_pending_ws,
        iff(contracts.contract_type_group in ('payg'), payg_work_submitted.contract_id is not null, null) as has_work_submitted_payg,
        coalesce(required_contracts.is_w9_tax_form_required, false) as is_w9_tax_form_required,
        coalesce(required_contracts.has_w9_tax_form_uploaded, false) as has_w9_tax_form_uploaded,
        iff(contract_first_version.start_date_on_creation is not null, true, false) as has_start_date_on_creation,
        iff(contract_first_version.end_date_on_creation is not null, true, false) as has_end_date_on_creation,
        iff(ms.contract_id is not null, true, false) as has_misclassification_signal,
        iff(addons.contract_id is null, null, iff(addons.is_active and addons.product_type = 'nda', true, false)) as has_nda_active,
        iff(addons.contract_id is null, null, iff(addons.is_active and addons.product_type = 'dpa', true, false)) as has_dpa_active,
        iff(addons.contract_id is null, null, iff(addons.is_active and addons.product_type = 'hofy', true, false)) as has_hofy_active,
        iff(addons.contract_id is null, null, iff(addons.is_active and addons.product_type = 'travel_insurance', true, false))
            as has_travel_insurance_active,
        iff(addons.contract_id is null, null, iff(addons.is_active and addons.product_type = 'we_work', true, false)) as has_wework_active,
        iff(addons.contract_id is null, null, iff(addons.is_active and addons.product_type = 'provided_equipment', true, false))
            as has_provided_equipment_active,
        shield_contracts.contract_id is not null as is_shielded,
        coalesce(et.is_hourly_compensation, false) as is_hourly_compensation,
        iff(contracts.contract_type_main = 'ic', iff(aic.contract_id is not null, true, false), null) as is_abandoned_ic_contract,
        iff(contracts.contract_type_main = 'gp' and embedded.payroll_legal_entity_id is not null, embedded.has_embedded_payroll_enabled, false)
            as is_usp_embedded_contract,

        -- Dates
        contracts.signed_completion_date,
        contracts.effective_date,
        et.start_date,
        coalesce(et.actual_end_date, contracts.completed_at) as actual_end_date,
        coalesce(et.expected_end_date, contracts.completion_date) as expected_end_date,
        coalesce(actual_end_date, expected_end_date) as end_date,
        et.employment_term_effective_date,
        eor_pay_dates.eor_expected_pay_date,
        contract_payments.paid_work_last_complete_month_amount_usd,
        start_date_buffer.start_date_buffer as eor_start_date_buffer,
        fr.first_revenue_date,

        -- Timestamps
        contracts.first_sign,
        contracts.contractor_signed_at,
        contracts.eor_signed_sow_at,
        contracts.eor_signed_ea_at,
        contracts.additional_information_reviewed_at,
        contracts.created_at,
        contracts.updated_at,
        activation_dates.activated_at,
        activation_dates.deactivated_at,
        contract_payments.first_payment_at,
        contract_payments.last_payment_at,
        invitation_sent_at.contractor_invited_at as ic_contractor_invited_at,
        invitation_sent_at.client_invited_at as ic_client_invited_at,
        contract_payments.next_payment_due_at,
        last_stat_change.last_status_updated_at,
        ms.latest_misclassification_signal_created_at,

        --Salary insights
        case
            when date(contracts.created_at) < '2021-11-29' then null  -- not in product before this date
            else iff(salary_insights.job_title is not null, true, false)
        end as is_salary_insight_match,
        salary_insights.confidence,

        -- Organizations
        org_country.numeric as org_country_id,
        org.name as company_name,
        org.legal_company_name_clean,
        org.company_size_segment,
        org.company_segment,
        org.industry,
        org.legal_entity_country_code,
        org_country.numeric as organization_country,
        org_country.name as org_country_full_name,
        org_country.common_name as org_country_common_name,
        org_country.official_name as org_country_official_name,
        org_country.deel_region as org_country_deel_region,
        org_country.sub_region as org_country_sub_region,
        org.deel_hr_access_status_changed_at,
        org.first_payment_date,

        -- Worker fields (profile of the worker of all contracts types)
        worker_profiles.profile_id as worker_profile_id,
        worker_profiles.user_id as worker_user_id,
        worker_country.numeric as worker_country_id,
        worker_profiles.worker_profile_type as worker_profile_type,
        worker_profiles.name as worker_name,
        worker_profiles.first_name as worker_first_name,
        worker_profiles.last_name as worker_last_name,
        worker_profiles.email as worker_email,
        worker_country.alpha_2 as worker_country,
        worker_country.name as worker_country_full_name,
        worker_country.common_name as worker_country_common_name,
        worker_country.official_name as worker_country_official_name,
        worker_country.deel_region as worker_country_deel_region,
        worker_country.sub_region as worker_country_sub_region,
        worker_profiles.citizen_country as worker_citizen_country,
        worker_profiles.residential_country as worker_residential_country,
        worker_profiles.tax_residence_country as worker_tax_residence_country,
        worker_profiles.legal_company_name as worker_legal_company_name,
        worker_profiles.company_country as worker_company_country,
        worker_profiles.domain as worker_domain,
        worker_profiles.job_title as worker_job_title,
        worker_profiles.kyc as worker_kyc,
        worker_profiles.created_at as worker_created_at,
        worker_profiles.email_onboarded_at as worker_email_onboarded_at,
        worker_profiles.last_login as worker_last_login_at,

        -- Client fields
        client_profiles.profile_id as client_profile_id,
        client_profiles.user_id as client_user_id,
        client_country.numeric as client_country_id,
        client_profiles.profile_type as client_profile_type,
        client_profiles.name as client_name,
        client_profiles.job_title as client_job_title,
        client_profiles.email as client_email,
        client_country.alpha_2 as client_country,
        client_country.name as client_country_full_name,
        client_country.deel_region as client_deel_region,
        client_country.sub_region as client_sub_region,
        client_profiles.legal_company_name as client_legal_company_name,
        client_profiles.company_country as client_company_country,
        client_profiles.domain as client_domain,
        client_profiles.kyc as client_kyc,
        contracts.client_signature,
        contracts.eor_signature_on_ea,
        contracts.client_signed_at,
        contracts.invited_client_email,
        client_profiles.created_at as client_created_at,
        client_profiles.email_onboarded_at as client_email_onboarded_at,
        client_profiles.last_login as client_last_login_at,

        -- Terminations
        ct.termination_id,
        ct.termination_reason_id,
        ct.termination_reason,
        ct.ic_termination_initiated_by_side,
        ct.termination_type,
        ct.termination_description,
        ct.hris_termination_status,
        ct.contract_id is not null as is_contract_terminated, -- To do: Check if status needs to be COMPLETED for EOR
        ct.is_termination_addressable,
        ct.termination_end_date,
        ct.termination_created_at,
        ct.termination_updated_at,
        ct.ic_termination_letter_created_at,
        ct.ic_termination_letter_signed_at,
        ct.ic_termination_letter_client_signed_at,
        ct.ic_termination_letter_worker_signed_at,
        ct.hris_termination_effective_from,
        ct.hris_termination_desired_end_date,
        ct.hris_termination_last_date_of_work,
        ct.hris_termination_client_confirmed_at,

        -- Salesforce
        org.account_id,
        org.account_name,
        org.account_csm_segment,
        org.cs_customer_tier,
        sf_owner.account_owner_id,
        account_owner.name as account_owner_name,
        account_owner.is_currently_active as is_account_owner_active,
        account_owner.products as account_owner_products,
        mgr.manager_id as account_owner_manager_id,
        mgr.name as account_owner_manager_name,
        csm_user.name as csm_name,
        csm_user.email as csm_email,
        csm_mgr.name as csm_manager_name,
        csm_user.segment as csm_segment,
        csm_user.title as csm_title,
        csm_user.sub_department as csm_sub_department,

        -- Hourly report
        contract_payments.latest_hourly_report_type,
        contract_payments.latest_hourly_report_status,
        contract_payments.latest_hourly_report_reported_at,

        -- cdd1 screenings
        cdd1.cdd1_status,
        cdd1.cdd1_created_at,
        cdd1.cdd1_updated_at,
        cdd1.cdd1_screening_number_per_organization,
        cdd1.cdd1_date_of_screening,

        -- cdd2 screenings
        cdd2.cdd2_status,
        cdd2.cdd2_created_at,
        cdd2.cdd2_updated_at,

        -- MSA Data
        msa.msa_unique_key,
        msa.msa_contract_id,
        -- To Do: Deprecate shield_msa_contract_id. Keeping it for now in case it is still used.
        shield_aggreements.msa_contract_id as shield_msa_contract_id,
        msa.msa_document_id,
        msa.msa_type,
        msa.msa_admin_dash_link,
        msa.msa_effective_date,
        msa.msa_deel_signed_at,
        msa.msa_client_signed_at,
        msa.msa_created_at,
        msa.msa_updated_at

    from
        contracts as contracts
        left join business_unit_contract_mapping as bucm
            on contracts.contract_type_main = bucm.contract_type_main
        left join {{ ref('base_team') }} as base_team
            on contracts.team_id = base_team.team_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor_contracts
            on contracts.contract_id = eor_contracts.contract_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor_emp_contracts
            on contracts.contract_id = eor_emp_contracts.employee_contract_id
        left join {{ ref('int_eor_expected_pay_dates') }} as eor_pay_dates
            on coalesce(eor_contracts.eor_id, eor_emp_contracts.eor_id) = eor_pay_dates.eor_id
        left join contracts as cs_employee
            on eor_contracts.employee_contract_id = cs_employee.contract_id
        left join {{ ref('stg_deel_public__seniority') }} as seniority
            on contracts.seniority_id = seniority.seniority_id
        left join {{ ref('int_eor_contract_org_referential') }} as employee_org
            on contracts.contract_id = employee_org.employee_contract_id
        left join {{ ref('stg_deel_mobility__subscriptions') }} as sub
            on contracts.contract_oid = sub.contract_oid
        left join contract_po_number as po_number
            on contracts.contract_id = po_number.contract_id
        left join {{ ref('stg_deel_public__salary_insights') }} as salary_insights
            on
                lower(salary_insights.job_title) = lower(contracts.job_title_name)
                and salary_insights.seniority_level = iff(contracts.seniority_id = 34, 2, contracts.seniority_id)
                and contracts.country = salary_insights.country
                and date(contracts.created_at) >= '2021-11-29'
                and contracts.created_at >= salary_insights.created_at
        left join {{ ref('stg_deel_public__work_statements') }} as work_statments
            on
                contracts.contract_id = work_statments.contract_id
                and work_statments.status = 'active'
        left join {{ ref('base_organization') }} as org
            on coalesce(base_team.organization_id, employee_org.organization_id) = org.organization_id
        left join salesforce_owner as sf_owner
            on base_team.organization_id = sf_owner.organization_id
        left join {{ ref('stg_salesforce_deel__users') }} as account_owner
            on sf_owner.account_owner_id = account_owner.user_id
        left join {{ ref('stg_salesforce_deel__users') }} as mgr
            on account_owner.manager_id = mgr.user_id
        left join {{ ref('stg_salesforce_deel__users') }} as csm_user
            on org.csm_id = csm_user.user_id
        left join {{ ref('stg_salesforce_deel__users') }} as csm_mgr
            on csm_user.manager_id = csm_mgr.user_id
        left join {{ ref('stg_deel_public__work_statements') }} as ws_pending
            on
                contracts.contract_id = ws_pending.contract_id
                and ws_pending.status = 'pending'
        left join tags
            on contracts.contract_id = tags.contract_id
        left join contract_first_version
            on contracts.contract_id = contract_first_version.contract_id
        left join payg_work_submitted
            on contracts.contract_id = payg_work_submitted.contract_id
        left join invitation_sent_at
            on contracts.contract_id = invitation_sent_at.contract_id
        left join premium_contracts
            on contracts.contract_id = premium_contracts.contract_id
        left join ic_paid_work_last_complete_month as ic_paid_work
            on contracts.contract_id = ic_paid_work.contract_id
        left join w9_required_contracts as required_contracts
            on contracts.contract_id = required_contracts.contract_id
        left join has_benefit_flag as has_benefit_flag
            on contracts.contract_id = has_benefit_flag.contract_id
        left join was_mass_upload_contract_flag as was_mass_upload
            on contracts.contract_id = was_mass_upload.contract_id
        left join has_background_check as has_background_check
            on contracts.contract_oid = has_background_check.contract_oid
        left join {{ ref('int_all_contracts_activation_dates') }} as activation_dates
            on contracts.contract_oid = activation_dates.contract_oid
        left join {{ ref('stg_deel_public__i9_sections_2') }} as i9_sections_2
            on contracts.employee_contract_id = i9_sections_2.contract_id
        left join {{ ref('stg_deel_public__i9_sections_1') }} as i9_sections_1
            on contracts.employee_contract_id = i9_sections_1.contract_id
        left join hris_profile_dimensions as hpd
            on
                contracts.hris_profile_id = hpd.hris_profile_id
                and contracts.contract_id = hpd.primary_contract_id
        left join {{ ref('countries') }} as org_country
            on org.billing_country_code = org_country.alpha_2
        left join {{ ref('int_client_profile_to_contract_mapping') }} as client_profiles
            on contracts.contract_id = client_profiles.contract_id
        left join {{ ref('countries') }} as client_country
            on client_profiles.country = client_country.alpha_2
        left join {{ ref('int_worker_profile_to_contract_mapping') }} as worker_profiles
            on contracts.contract_id = worker_profiles.contract_id
        left join {{ ref('countries') }} as worker_country
            on worker_profiles.country = worker_country.alpha_2
        left join {{ ref('int_contract_terminations') }} as ct
            on contracts.contract_id = ct.contract_id
        left join {{ ref('int_ic_contract_terminations') }} as ict
            on contracts.contract_id = ict.contract_id
        left join latest_hourly_report as hr
            on contracts.contract_id = hr.contract_id
        left join cdd1_screenings as cdd1
            on org.organization_id = cdd1.organization_id
        left join cdd2_screenings as cdd2
            on org.organization_id = cdd2.organization_id
        left join last_status_change as last_stat_change
            on contracts.contract_id = last_stat_change.contract_id
        left join start_date_buffer as start_date_buffer
            on
                contracts.country = start_date_buffer.country_code
                and contracts.contract_type in ('eor', 'employee')
        left join contracts_w_misclassification_signal as ms
            on contracts.contract_id = ms.contract_id
        left join contract_addons as addons
            on contracts.contract_id = addons.contract_id
        left join provided_equipments as pe
            on contracts.contract_id = pe.contract_id
        left join {{ ref('int_contract_hiring_objectives') }} as ho
            on contracts.contract_id = ho.contract_id
        left join last_contract_per_worker as lcpw
            on contracts.contract_id = lcpw.contract_id
        left join first_revenue as fr
            on contracts.contract_id = fr.contract_id
        left join {{ ref('int_contract_msa') }} as msa
            on contracts.contract_id = msa.contract_id
        left join {{ ref('int_employment_terms') }} as et
            on
                contracts.contract_id = et.contract_id
                and et.is_active_employment_term
        left join {{ ref('stg_deel_public__shield_contracts') }} as shield_contracts
            on contracts.contract_id = shield_contracts.contract_id
        left join {{ ref('stg_deel_public__shield_agreements') }} as shield_aggreements
            on shield_contracts.shield_agreement_datum_id = shield_aggreements.shield_agreement_id
        left join abandoned_ic_contracts as aic
            on contracts.contract_id = aic.contract_id
        left join contract_payments
            on contracts.contract_id = contract_payments.contract_id
        left join embedded_contracts as embedded
            on contracts.client_legal_entity_id = embedded.payroll_legal_entity_id
)

select *
from final
