-- fact_eor_contracts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor'],
    enabled = False
) }}

with deel_eor_countries as (
    select distinct country
    from {{ ref('stg_deel_public_eor__eors') }}
    where is_deel = 'true'
),

pivoted_onboarding_steps as (
    select
        eor_contract_id,
        max(case when name = 'additional_details' then status end) as step_additional_details,
        max(case when name = 'bank_details' then status end) as step_bank_details,
        max(case when name = 'compliance_docs' then status end) as step_compliance_docs,
        max(case when name = 'deposit' then status end) as step_deposit,
        max(case when name = 'sexual_harassment_training' then status end) as step_sexual_harassment_training,
        max(case when name = 'sign_contract' then status end) as step_sign_contract,
        max(case when name = 'sign_up' then status end) as step_sign_up,
        min(case when name = 'sign_up' and status = 'done' then created_at end) as step_signup_at,
        max(case when name = 'signing_bonus' then status end) as step_signing_bonus
    from {{ ref('stg_deel_public__employee_onboarding_steps') }}
    group by 1
),

has_uptodate_bank_info as (
    select
        employee_profile_id,
        updated_at as bank_info_updated_at,
        payload as bank_info_payload
    from {{ ref('stg_deel_public__employee_bank_info') }}
    where status = 'approved'
),

temp_contract_requirements as (
    select
        ec.eor_contract_id,
        ec.contract_id,
        ec.employee_profile_id,
        c.country,
        c.state,
        cr.contract_requirement_id as requirement_id,
        cr.is_optional,
        coalesce(ctf.file_name, conf.file_name) as filename
    from
        {{ ref('stg_deel_public__eor_contracts') }} as ec
        left join {{ ref('stg_deel_public__contract') }} as c
            on
                ec.contract_id = c.contract_id
                and c.contract_type = 'eor'
        inner join {{ ref('stg_deel_public__contract_requirements') }} as cr
            on
                c.country = cr.country
                and (c.state = cr.state or cr.state is null or c.state is null)
                and cr.type = 'employee'
        left join {{ ref('stg_deel_public__contract_files') }} as ctf
            on
                c.contract_id = ctf.contract_id
                and cr.contract_requirement_id = ctf.contract_requirement_id
        left join {{ ref('stg_deel_public__contractor_files') }} as conf
            on ec.employee_profile_id = conf.profile_id
),

contract_requirements_summary as (
    select
        eor_contract_id,
        contract_id,
        count(distinct requirement_id) as total_requirements,
        count(distinct case when (is_optional != 'true' or is_optional is null) then requirement_id end) as total_non_optional_requirements,
        count(distinct case when filename is not null then requirement_id end) as total_uploaded_files,
        count(distinct case when (is_optional != 'true' or is_optional is null) and filename is not null then requirement_id end)
            as total_non_optional_uploaded_files,
        count(distinct requirement_id) - count(distinct case when filename is not null then requirement_id end) as total_missing_files,
        count(distinct case when (is_optional != 'true' or is_optional is null) then requirement_id end)
        - count(distinct case when (is_optional != 'true' or is_optional is null) and filename is not null then requirement_id end)
            as total_non_optional_missing_files
    from temp_contract_requirements
    group by 1, 2
),

eor_contract_accruing_deposits as (
    select
        ec.eor_contract_id,
        --i.currency,  -- same as ec.currency below
        --i.payment_currency,
        min(i.created_at) as first_acrrual_deposit_created_at,
        min(i.paid_at) as first_acrrual_deposit_paid_at,
        count(*) as count_accrual_deposits,
        sum(hr.total) as total_acrrual_deposit_paid,
        sum(hr.total / i.fx_rate) as total_acrrual_deposit_paid_usd
    from
        {{ ref('int_eor_contracts') }} as ec
        inner join {{ ref('stg_deel_public__hourly_report') }} as hr
            on
                ec.contract_id = hr.contract_id
                and hr.status = 'paid'
                and (hr.type = 'deposit' or hr.description ilike '%Accrued Severance Deposit%')
        inner join {{ ref('base_invoices') }} as i
            on
                hr.invoice_id = i.invoice_id
                and i.type in ('EOR_FIRST_PAYMENT', 'PAYMENT', 'EOR_MANAGEMENT_FEE')
    group by 1
),

active_payroll as (
    select distinct eor_contract_id
    from {{ ref('stg_deel_public__payrolls') }}
    where
        current_date() between start_at::date and ends_at::date
),

active_payslips as (
    select
        eor_contract_id,
        count(*) as total_active_payslips,
        sum(iff(status = 'pending_approval', 1, 0)) as total_active_payslips_pending_approval,
        sum(iff(status = 'approved', 1, 0)) as total_active_payslips_approved
    from {{ ref('stg_deel_public__payslips') }}
    where
        deleted_at is null
        and current_date() between from_date::date and to_date::date
    group by 1
),

-- Last updated dates (changelogs)

invoices_updated as (
    select
        ec.eor_contract_id,
        max(i.updated_at) as latest_invoice_updated_at
    from
        {{ ref('base_invoices') }} as i
        inner join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on i.contract_id = ec.contract_id
    group by 1
),

onhold_profile_notes as (
    select
        pn.profile_id,
        max(coalesce(pn.modified_at, pn.created_at)) as last_onhold_note_created_at
    from {{ ref('fact_profile_notes') }} as pn
    where pn.ex_tag = 'ex_onhold'
    group by 1
),

last_profile_note as (
    select
        pn.profile_id,
        max(coalesce(pn.modified_at, pn.created_at)) as last_profile_note_created_at
    from {{ ref('fact_profile_notes') }} as pn
    group by 1
),

ammendments_count as (
    select
        ch.contract_id,
        count(*) as ammendments_count
    from {{ ref('int_contract_statuses_history') }} as ch
    where ch.is_quote_ammendment = 1
    group by 1
),

-- ToDo: Deprecate healthcare changelogs

health_plan_changes as (
    select
        eor_contract_id,
        dbt_valid_from,
        dbt_valid_to,
        health_plan_id,
        lag(health_plan_id) over (partition by eor_contract_id order by dbt_valid_from) as previous_health_plan_id
    from
        {{ ref('eor_contract_snapshot') }}
    qualify
        row_number() over (partition by eor_contract_id order by dbt_valid_from) != 1
        and coalesce(lag(health_plan_id) over (partition by eor_contract_id order by dbt_valid_from), 0) != coalesce(health_plan_id, 0)
),

last_health_plan_update as (
    select
        eor_contract_id,
        min(dbt_valid_from) as health_plan_enrolled_at,
        max(dbt_valid_from) as health_plan_updated_at
    from health_plan_changes
    group by 1
),

employee_selected_health_plan_changes as (
    select
        eor_contract_id,
        dbt_valid_from,
        dbt_valid_to,
        employee_selected_health_plan_id,
        lag(employee_selected_health_plan_id) over (partition by eor_contract_id order by dbt_valid_from) as previous_health_plan_id
    from
        {{ ref('eor_contract_snapshot') }}
    qualify
        coalesce(lag(employee_selected_health_plan_id) over (partition by eor_contract_id order by dbt_valid_from), 0)
        != coalesce(employee_selected_health_plan_id, 0)
),

last_employee_selected_health_plan_update as (
    select
        eor_contract_id,
        min(dbt_valid_from) as health_plan_enrolled_at,
        max(dbt_valid_from) as health_plan_updated_at
    from employee_selected_health_plan_changes
    group by 1
),

was_first_time_healthcare_enrolled as (
    select
        eor_contract_id,
        min(dbt_valid_from) as first_time_healthcare_enrolled
    from
        {{ ref('eor_contract_snapshot') }}
    where health_insurance_plan_status = 'SIGNED_UP'
    group by 1
),

was_first_time_healthcare_offered as (
    select
        eor_contract_id,
        min(dbt_valid_from) as first_time_healthcare_offered
    from
        {{ ref('eor_contract_snapshot') }}
    where health_insurance_offer_status = 'OFFERED'
    group by 1
),

eor_contract_changes as (
    select
        eor_contract_id,
        dbt_valid_from,
        dbt_valid_to
    from
        {{ ref('eor_contract_snapshot') }}
    qualify
        row_number() over (partition by eor_contract_id order by dbt_valid_from) != 1
        and (
            coalesce(lag(employment_country) over (partition by eor_contract_id order by dbt_valid_from), '0') != coalesce(employment_country, '0')
            or coalesce(lag(employment_state) over (partition by eor_contract_id order by dbt_valid_from), '0') != coalesce(employment_state, '0')
            or coalesce(lag(health_allowance) over (partition by eor_contract_id order by dbt_valid_from), '0') != coalesce(health_allowance, '0')
            or coalesce(lag(health_settings['healthCoverAll']::text) over (partition by eor_contract_id order by dbt_valid_from), '')
            != coalesce(health_settings['healthCoverAll']::text, '')
            or coalesce(lag(health_settings['healthCoverDependents']::text) over (partition by eor_contract_id order by dbt_valid_from), '')
            != coalesce(health_settings['healthCoverDependents']::text, '')
        )
),

last_eor_contract_changes as (
    select
        eor_contract_id,
        max(dbt_valid_from) as eor_contract_updated_at
    from eor_contract_changes
    group by 1
),

eor_sow_changes as (
    select
        eor_contract_id,
        dbt_valid_from,
        dbt_valid_to
    from
        {{ ref('eor_sow_snapshot') }}
    where
        status = 'active'
    qualify
        row_number() over (partition by eor_contract_id order by dbt_valid_from) != 1
        and (
            coalesce(lag(start_date) over (partition by eor_contract_id order by dbt_valid_from), '2000-01-01') != coalesce(start_date, '2000-01-01')
            or coalesce(lag(end_date) over (partition by eor_contract_id order by dbt_valid_from), '2000-01-01') != coalesce(end_date, '2000-01-01')
            or coalesce(lag(late_start_date) over (partition by eor_contract_id order by dbt_valid_from), '2000-01-01')
            != coalesce(late_start_date, '2000-01-01')
            or coalesce(lag(employee_legal_name) over (partition by eor_contract_id order by dbt_valid_from), '') != coalesce(employee_legal_name, '')
            or coalesce(lag(employee_email) over (partition by eor_contract_id order by dbt_valid_from), '') != coalesce(employee_email, '')
            or coalesce(lag(salary) over (partition by eor_contract_id order by dbt_valid_from), 0) != coalesce(salary, 0)
        )
),

last_eor_sow_changes as (
    select
        eor_contract_id,
        max(dbt_valid_from) as eor_sow_updated_at
    from eor_sow_changes
    group by 1
),

eor_salary_changes as (
    select
        eor_contract_id,
        effective_date,
        dbt_valid_from,
        dbt_valid_to
    from
        {{ ref('eor_sow_snapshot') }}
    where
        status = 'active'
    qualify
        coalesce(lag(salary) over (partition by eor_contract_id order by dbt_valid_from), 0) != coalesce(salary, 0)
),

current_eor_salary_date as (
    select
        eor_contract_id,
        effective_date as salary_effective_at
    from eor_salary_changes
    -- want the effective_date for the latest valid salary_change
    qualify
        row_number() over (partition by eor_contract_id order by dbt_valid_from desc) = 1
),

contract_changes as (
    select
        contract_id,
        dbt_valid_from,
        dbt_valid_to
    from
        {{ ref('contract_snapshot') }}
    qualify
        row_number() over (partition by contract_id order by dbt_valid_from) != 1
        and (
            coalesce(lag(effective_date) over (partition by contract_id order by dbt_valid_from), '2000-01-01')
            != coalesce(effective_date, '2000-01-01')
            or coalesce(lag(completed_at) over (partition by contract_id order by dbt_valid_from), '2000-01-01')
            != coalesce(completed_at, '2000-01-01')
            or coalesce(lag(currency) over (partition by contract_id order by dbt_valid_from), '') != coalesce(currency, '')
        )
),

last_contract_changes as (
    select
        contract_id,
        max(dbt_valid_from) as contract_updated_at
    from contract_changes
    group by 1
),

contractor_changes as (
    select
        id as profile_id,
        dbt_valid_from,
        dbt_valid_to
    from
        {{ ref('deel_public__profile_snapshot') }}
    where profile_type = 'contractor'
    qualify
        row_number() over (partition by id order by dbt_valid_from) != 1
        and (
            coalesce(lag(company['personal']['firstName']::varchar) over (partition by id order by dbt_valid_from), '')
            != coalesce(company['personal']['firstName']::varchar, '')
            or coalesce(lag(company['personal']['lastName']::varchar) over (partition by id order by dbt_valid_from), '')
            != coalesce(company['personal']['lastName']::varchar, '')
            or coalesce(lag(company['personal']['birthDate']::varchar) over (partition by id order by dbt_valid_from), '')
            != coalesce(company['personal']['birthDate']::varchar, '')
            or coalesce(lag(company['personal']['country']::varchar) over (partition by id order by dbt_valid_from), '')
            != coalesce(company['personal']['country']::varchar, '')
            or coalesce(lag(company['personal']['city']::varchar) over (partition by id order by dbt_valid_from), '')
            != coalesce(company['personal']['city']::varchar, '')
            or coalesce(lag(company['personal']['street']::varchar) over (partition by id order by dbt_valid_from), '')
            != coalesce(company['personal']['street']::varchar, '')
            or coalesce(lag(company['personal']['zip']::varchar) over (partition by id order by dbt_valid_from), '')
            != coalesce(company['personal']['zip']::varchar, '')
            or lag(coalesce(
                company['personal']['province']::varchar,
                company['province']::varchar,
                company['state']::varchar,
                company['personal']['state']::varchar,
                ''
            ))
                over (partition by id order by dbt_valid_from
                )
            != coalesce(
                company['personal']['province']::varchar,
                company['province']::varchar,
                company['state']::varchar,
                company['personal']['state']::varchar,
                ''
            )
        )
),

last_contractor_changes as (
    select
        profile_id,
        max(dbt_valid_from) as contractor_updated_at
    from contractor_changes
    group by 1
),

eor_adjustments as (

    select
        eor_contract_id,
        count(case when status = 'NEEDS_APPROVAL' then adjustment_request_id end) as adjustments_needing_approval,
        count(case when has_fixed_adjustment_from_quote_flow = true then adjustment_request_id else false end) as has_fixed_adjustment_from_quote_flow
    from
        {{ ref('int_eor_adjustment_requests') }}
    group by 1

),

terminations as (
    select
        t.eor_contract_id,
        t.desired_end_date as requested_termination_date,
        t.status as termination_status,
        t.created_at as termination_requested_at,
        t.type as termination_type,
        t.custom_termination_reason_id,
        t.is_eligible_for_rehire
    from {{ ref('eor_termination_flows') }} as t
    where
        t.status != 'CANCELLED'
        and t.cancelled_at is null
    qualify row_number() over (partition by t.eor_contract_id order by t.created_at desc) = 1
),

cancellations as (
    select
        eor_contract_id,
        current_step,
        cancelled_timestamp
    from {{ ref('base_eor_employee_onboarding_flows') }}
    where current_step = 'Cancelled'
),

has_invoices_w_mobility_revenue as (
    select distinct contract_id
    from
        {{ ref('fact_eor_revenues') }}
    where mobility_revenue_usd > '0'
),

has_invoices_w_mobility_mgmt_fee as (
    select distinct contract_id
    from
        {{ ref('fact_eor_revenues') }}
    where mobility_management_fee_usd > '0'
),

contract_action_events as (
    select
        contract_id,
        min(case when event_action = 'CONTRACTOR_SIGN' then created_at end) as quote_sent_to_client_at
    from
        {{ ref('int_contract_action_events') }}
    group by 1
),

eor_country_data as (
    select
        country_data_id,
        is_fx_currency_allowed,
        is_ea_wet_ink_signature_required
    from {{ ref('dim_eor_country_data') }}
),

redline_request as (
    select
        eor_contract_id,
        min(created_at) as first_redline_requested_at,
        count(redline_request_id) as redline_request_count
    from {{ ref('int_eor_redline_requests') }}
    group by 1
),

final as (
    select
        ec.eor_contract_id,
        ec.active_eor_sow_id,
        ec.contract_id,
        ec.employee_contract_id,
        ec.employee_profile_id,
        ec.health_plan_id,
        ec.eor_id,
        ec.refund_client_method_id,
        ec.created_at,
        ec.eor_contract_updated_at,
        ec.quote_requested_at,
        ec.quote_rejection_reason,
        ec.first_rejection_type,
        ec.first_rejection_reason,
        ec.first_rejection_message,
        ec.first_rejection_at,
        ec.quote_responded_at,
        cae.quote_sent_to_client_at,
        ec.start_date,  -- ec.start_date subset of es.start_date
        ec.late_start_date,
        ec.actual_start_date,
        ec.end_date,
        ec.benefit_reporting_end_date,
        ec.eor_expected_pay_date,
        ec.exclusivity_end,
        ec.employment_country,
        coalesce(ec.supports_automatic_quote_generation, false) as supports_automatic_quote_generation,
        ec.country_data_version_id,
        ec.employment_state,
        ec.sow_effective_date,
        ec.sow_status,
        ec.scope,
        ec.job_title,
        ec.employee_legal_name,
        ec.employee_email,
        ec.employee_address,
        ec.employee_nationality,
        ec.employee_personal_id,
        ec.employment_type,
        ec.employee_qualification,
        ec.sent_to_client_at,
        ec.sent_to_employee_at,
        ec.currency,
        ec.first_month_employer_cost,
        ec.first_month_salary,
        ec.employer_cost,
        ec.salary,
        ec.salary_usd,
        ec.signing_bonus,
        ec.signing_bonus_usd,
        ec.signing_bonus is not null as has_signing_bonus,
        ec.deposit_months,
        ec.health_allowance,
        ec.health_insurance_plan_status,
        ec.health_insurance_amount_paid,
        ec.number_of_dependents_on_plan,
        ec.health_insurance_update_at,
        ec.employee_selected_health_plan_id,
        ec.health_insurance_registration_number,
        ec.health_settings,
        ec.health_setting_cover_all,
        ec.health_setting_cover_dependents,
        ec.health_insurance_offer_status,
        ec.health_allowance_realized,
        ec.health_insurance_amount_realized,
        ec.health_insurance_last_ingest_at,
        ec.has_work_visa,
        ec.quote,
        ec.proof_of_work_status,
        ec.proof_of_work_expiration_date,
        ec.management_fee_usd,
        ec.management_fee,
        ec.health_benefit,
        ec.variable,
        ec.annual_variable_compensation,
        ec.variable is not null as has_variable_compensation,
        ec.organization_type,
        ec.holidays_type,
        ec.probation_period_type,
        ec.probation_period,
        ec.probation_period is not null as has_probation_period,
        dateadd(day, ec.probation_period, ec.actual_start_date) as end_of_probation_period,
        ec.time_off_type,
        ec.is_definite_contract,
        ec.is_ea_review_enabled,
        ec.ea_client_reviewed_at,
        ec.ea_request_changes_reason,
        eorcountry.is_fx_currency_allowed,
        ec.is_fx_contract,
        ec.is_auto_quote_validation_passed,
        eorcountry.is_ea_wet_ink_signature_required,
        ec.ending_type,
        ec.ending_additional_info,
        ec.ending_additional_info['reason'] as ending_info_reason,
        ec.ending_approval_status,
        ec.ending_approved_at,
        ec.end_date_confirmed_at,
        ec.ending_documents_confirmed_at,
        ec.ending_final_payment_confirmed_at,
        ec.registered_by_icp,
        ec.registered_by_icp_at,
        ec.is_final_invoice_paid,
        ec.was_migrated_to_gp,
        ec.is_payroll_eligible,
        ec.cancellation_reason,
        ec.cancellation_message,
        ec.is_employee_onboarding_delayed,
        ec.is_early_invoice_enabled,
        ec.deel_sign_sow_at,
        ec.client_sign_sow_at,
        ec.employee_sign_ea_at,
        ec.deel_countersign_ea_at,
        ec.is_tenure_shorter_than_6_months,
        ec.termination_end_date,
        -- MSA fields
        ec.msa_template_name,
        ec.msa_has_attachment,
        ec.msa_effective_date,
        ec.msa_deel_signed_at,
        ec.msa_client_signed_at,
        ec.is_offboarding_fee_required,
        -- Custom fields
        ec.is_fully_countersigned,
        ec.created_date_category,
        -- Deposit fields
        ec.first_deposit_created_at,
        ec.first_deposit_due_at,
        ec.first_deposit_paid_at,
        ec.count_deposits,
        ec.total_deposit_paid,
        ec.total_deposit_paid_usd,
        -- Rev fields
        ec.eor_management_commission,
        -- Severance accrual fields
        ec.severance_accrual_amount_paid,
        ec.severance_accrual_total_amount,
        ec.severance_accrual_status,
        ec.severance_accrual_paid_months,
        ec.severance_accrual_total_months,

        -- Mobility Fields
        coalesce(himr.contract_id is not null, false) as has_mobility_revenue,
        coalesce(himmf.contract_id is not null, false) as has_mobility_management_fee_revenue,
        ec.has_mobility_management_fee_subscription,

        -- Cancellation related fields
        c.eor_contract_id is not null as is_onboarding_cancelled,
        c.cancelled_timestamp as onboarding_cancelled_at,

        -- Termination related fields
        t.termination_requested_at,
        t.requested_termination_date,
        t.termination_type,
        t.termination_status,
        iff(t.termination_status in ('AWAITING_REFUND', 'AWAITING_TRIAGE', 'PROCESSING'), 1, 0) as is_termination_in_progress,
        iff(t.termination_status in ('COMPLETED'), 1, 0) as is_termination_completed,
        iff(t.termination_requested_at < end_of_probation_period, true, false) as has_termination_requested_during_probation_period,

        -- Redline request fields
        rr.eor_contract_id is not null as has_redline_request,
        rr.first_redline_requested_at,
        rr.redline_request_count,

        -- Fact custom fields
        case
            when deorc.country is not null then 1
            else 0
        end as is_deel_covered_country,
        pos.step_additional_details,
        pos.step_bank_details,
        pos.step_compliance_docs,
        pos.step_deposit,
        pos.step_sexual_harassment_training,
        pos.step_sign_contract,
        pos.step_sign_up,
        pos.step_signup_at,
        pos.step_signing_bonus,
        hubi.bank_info_updated_at,
        hubi.bank_info_payload,
        crs.total_requirements,
        crs.total_non_optional_requirements,
        crs.total_uploaded_files,
        crs.total_non_optional_uploaded_files,
        crs.total_missing_files,
        crs.total_non_optional_missing_files,
        ecad.total_acrrual_deposit_paid,
        ecad.total_acrrual_deposit_paid_usd,
        case
            when aproll.eor_contract_id is not null then 1
            else 0
        end as is_active_payroll,
        apslip.total_active_payslips,
        apslip.total_active_payslips_pending_approval,
        apslip.total_active_payslips_approved,
        aco.ammendments_count,
        -- Last updated fields
        case
            when date_part('day', invup.latest_invoice_updated_at) >= 15 then true
            when date_part('day', invup.latest_invoice_updated_at) < 15 then false
        end as invoice_updated_after_15th,
        case
            when date_part('day', invup.latest_invoice_updated_at) >= 25 then true
            when date_part('day', invup.latest_invoice_updated_at) < 25 then false
        end as invoice_updated_after_25th,
        opn.last_onhold_note_created_at,
        iff(opn.last_onhold_note_created_at is null, false, true) as is_ex_onhold,
        lpn.last_profile_note_created_at,
        lhpu.health_plan_updated_at,
        lhpu.health_plan_enrolled_at,
        leshpu.health_plan_updated_at as employee_selected_health_plan_updated_at,
        leshpu.health_plan_enrolled_at as employee_selected_health_plan_enrolled_at,
        wftho.first_time_healthcare_offered,
        wfthe.first_time_healthcare_enrolled,
        iff(wftho.first_time_healthcare_offered is null, false, true) as was_healthcare_ever_offered,
        iff(wfthe.first_time_healthcare_enrolled is null, false, true) as was_healthcare_ever_enrolled,
        iff(eoradj.adjustments_needing_approval > 0, true, false) as has_adjs_to_approve,
        iff(eoradj.has_fixed_adjustment_from_quote_flow > 0, true, false) as has_fixed_adjustment_from_quote_flow,
        -- if salary changes before start date use start date
        convert_timezone(
            case ec.timezone -- Move case to fact_contract and read from it
                when 'Europe/Saratov' then 'Etc/GMT-4'
                when 'Africa/Casablanca' then 'Etc/GMT-1'
                when 'Europe/Saratov' then 'Etc/GMT-4'
                when 'Asia/Atyrau' then 'Etc/GMT-5'
                when 'Asia/Qostanay' then 'Etc/GMT-6'
                when 'Asia/Yangon' then 'Asia/Rangoon'
                when 'Asia/Famagusta' then 'Asia/Nicosia'
                when 'America/Nuuk' then 'America/Godthab'
                when 'America/Punta_Arenas' then 'America/Santiago'
                else coalesce(ec.timezone, 'UTC')
            end, cesd.salary_effective_at
        ) as salary_effective_timezone,
        iff(salary_effective_timezone < ec.actual_start_date, ec.actual_start_date, salary_effective_timezone) as salary_effective_at,
        {{ dbt_greatest(['ec.eor_contract_updated_at', 'lesc.eor_sow_updated_at']) }} as updated_at,
        {{ dbt_greatest(['lecc.eor_contract_updated_at', 'lesc.eor_sow_updated_at', 'lcc.contract_updated_at', 'lconc.contractor_updated_at']
        ) }} as start_end_date_updated_at --noqa: PRS
    from
        {{ ref('int_eor_contracts') }} as ec
        -- Fact custom fields
        left join deel_eor_countries as deorc
            on ec.employment_country = deorc.country
        left join pivoted_onboarding_steps as pos
            on ec.eor_contract_id = pos.eor_contract_id
        left join has_uptodate_bank_info as hubi
            on ec.employee_profile_id = hubi.employee_profile_id
        left join contract_requirements_summary as crs
            on ec.eor_contract_id = crs.eor_contract_id
        left join eor_contract_accruing_deposits as ecad
            on ec.eor_contract_id = ecad.eor_contract_id
        left join active_payroll as aproll
            on ec.eor_contract_id = aproll.eor_contract_id
        left join active_payslips as apslip
            on ec.eor_contract_id = apslip.eor_contract_id
        left join ammendments_count as aco
            on ec.contract_id = aco.contract_id
        -- Last updated fields
        left join invoices_updated as invup
            on ec.eor_contract_id = invup.eor_contract_id
        left join onhold_profile_notes as opn
            on ec.employee_profile_id = opn.profile_id
        left join last_profile_note as lpn
            on ec.employee_profile_id = lpn.profile_id
        -- Once healthcare enrolment reports are migrated, deprecate these columns
        -- Check with @Maciej before deprecating incase of non-healthcare updated field
        left join last_health_plan_update as lhpu
            on ec.eor_contract_id = lhpu.eor_contract_id
        left join last_employee_selected_health_plan_update as leshpu
            on ec.eor_contract_id = leshpu.eor_contract_id
        left join last_eor_contract_changes as lecc
            on ec.eor_contract_id = lecc.eor_contract_id
        left join last_eor_sow_changes as lesc
            on ec.eor_contract_id = lesc.eor_contract_id
        left join current_eor_salary_date as cesd
            on ec.eor_contract_id = cesd.eor_contract_id
        left join last_contract_changes as lcc
            on ec.contract_id = lcc.contract_id
        left join last_contractor_changes as lconc
            on ec.employee_profile_id = lconc.profile_id
        left join was_first_time_healthcare_offered as wftho
            on ec.eor_contract_id = wftho.eor_contract_id
        left join was_first_time_healthcare_enrolled as wfthe
            on ec.eor_contract_id = wfthe.eor_contract_id
        left join eor_adjustments as eoradj
            on ec.eor_contract_id = eoradj.eor_contract_id
        left join terminations as t
            on ec.eor_contract_id = t.eor_contract_id
        left join cancellations as c
            on ec.eor_contract_id = c.eor_contract_id
        left join has_invoices_w_mobility_revenue as himr
            on ec.contract_id = himr.contract_id
        left join has_invoices_w_mobility_mgmt_fee as himmf
            on ec.contract_id = himmf.contract_id
        left join contract_action_events as cae
            on ec.contract_id = cae.contract_id
        left join eor_country_data as eorcountry
            on ec.country_data_version_id = eorcountry.country_data_id
        left join redline_request as rr
            on ec.eor_contract_id = rr.eor_contract_id
)

select *
from final
