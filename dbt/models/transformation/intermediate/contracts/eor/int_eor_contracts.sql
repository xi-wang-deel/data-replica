-- int_eor_contracts.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with conversion_for_pricing_amount as (
    select
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
    where conversion_date::date = current_date - interval '1 day'
),

-- To do: Source from new deposits table/s (int_eor_deposit_liabilities)
grouped_deposits as (
    select
        ed.eor_contract_id,
        min(ed.created_at) as first_deposit_created_at,
        min(ed.due_date) as first_deposit_due_at,
        min(i.paid_at) as first_deposit_paid_at,
        max(ed.updated_at) as updated_at,
        count(*) as count_deposits,
        round(sum(i.amount), 2) as total_deposit_paid,
        round(sum(i.amount_usd), 2) as total_deposit_paid_usd
    from
        {{ ref('stg_deel_public__deposits') }} as ed
        inner join {{ ref('base_invoices') }} as i
            on
                ed.invoice_id = i.invoice_id
                and i.is_paid
                and i.type = 'EOR_DEPOSIT'
    group by 1
),

-- To do: Source from new deposits table/s
severance_accruals as (
    select
        eor_contract_id,
        type,
        total_months,
        months_left,
        total_months - months_left as paid_months,
        status,
        total as total_amount,
        round(total_amount / total_months * paid_months, 2) as amount_paid
    from {{ ref('stg_deel_public_eor__deposit_accruals') }}
    where
        status = 'active'
        and type = 'SEVERANCE'
),

proof_of_work_details as (
    select
        cf.profile_id,
        cf.status as pow_status,
        r.country,
        p.pow_expiration_date
    from {{ ref('stg_deel_public__contractor_files') }} as cf
        left join {{ ref('stg_deel_public__contract_requirements') }} as r
            on cf.requirement_id = r.contract_requirement_id
        left join {{ ref('stg_deel_public__profile') }} as p
            on cf.profile_id = p.profile_id
    where
        r.category = 'proof_of_employment_eligibility'
        and r.is_obsolete = false
    qualify
        row_number() over (partition by cf.profile_id, r.country order by cf.created_at desc) = 1
),

proof_of_work_details_mobility as (
    select
        vi.expiration_date,
        vi.status,
        stg_c.contract_id
    from {{ ref('stg_deel_mobility__visas') }} as vi
        left join {{ ref('stg_deel_mobility__contracts') }} as cs
            on vi.contract_id = cs.id
        left join {{ ref('stg_deel_public__contract') }} as stg_c
            on cs.contract_oid = stg_c.contract_oid
    qualify
        row_number() over (partition by stg_c.contract_id order by vi.expiration_date desc nulls last) = 1
),

eor_final_payments as (
    select
        efp.eor_contract_id,
        count(distinct i.invoice_id) as ct
    from {{ ref('stg_deel_public__eor_final_payments') }} as efp
        inner join {{ ref('stg_deel_public__payment_cycle') }} as pc
            on efp.cycle_id = pc.payment_cycle_id
        inner join {{ ref('stg_deel_public__hourly_report') }} as hr
            on pc.payment_cycle_id = hr.payment_cycle_id
        inner join {{ ref('base_invoices') }} as i
            on hr.invoice_id = i.invoice_id
    where
        i.deleted_at is null
        and hr.deleted_at is null
        and i.status in ('paid')
        and i.type = 'PAYMENT'
    group by 1
    having ct > 0
),

employee_cost_country as (
    select
        country_id,
        country_code,
        supports_automatic_quote_generation
    from {{ ref('stg_deel_public__employment_cost_countries') }}
    where is_published = true
    qualify row_number() over (partition by country_code order by updated_at desc) = 1 -- workaround for a bug where there can be two active country_codes
),

termination_end_date as (
    select
        eor_contract_id,
        end_date,
        status,
        created_at
    from {{ ref('stg_deel_eor_experience__termination_flows') }}
    where status != 'CANCELLED'
),

quote_rejection_logs as (

    select
        eor_contract_id,
        rejection_type,
        rejection_reason,
        rejection_message,
        created_at
    from {{ ref('stg_deel_public__eor_quote_rejections') }}
    qualify
        row_number() over (partition by eor_contract_id order by created_at asc) = 1
),

contract_action_events as (
    select
        contract_id,
        min(case when event_action = 'CONTRACTOR_SIGN' then created_at end) as quote_sent_to_client_at
    from
        {{ ref('int_contract_action_events') }}
    group by 1
),

pivoted_onboarding_steps as (
    select
        eos.eor_contract_id,
        max(case when eos.name = 'additional_details' then eos.status end) as step_additional_details,
        max(case when eos.name = 'additional_details' and eos.status = 'done' then coalesce(st.created_at, eos.ended_at) end)
            as step_additional_details_completed_at,
        max(case when eos.name = 'bank_details' then eos.status end) as step_bank_details,
        max(case when eos.name = 'bank_details' and eos.status = 'done' then coalesce(st.created_at, eos.ended_at) end)
            as step_bank_details_completed_at,
        max(case when eos.name = 'compliance_docs' then eos.status end) as step_compliance_docs,
        max(case when eos.name = 'compliance_docs' and eos.status = 'done' then coalesce(st.created_at, eos.ended_at) end)
            as step_compliance_docs_completed_at,
        max(case when eos.name = 'deposit' then eos.status end) as step_deposit,
        max(case when eos.name = 'deposit' and eos.status = 'done' then coalesce(st.created_at, eos.ended_at) end) as step_deposit_completed_at,
        max(case when eos.name = 'sexual_harassment_training' then eos.status end) as step_sexual_harassment_training,
        max(case when eos.name = 'sexual_harassment_training' and eos.status = 'done' then coalesce(st.created_at, eos.ended_at) end)
            as step_sexual_harassment_training_completed_at,
        max(case when eos.name = 'sign_contract' then eos.status end) as step_sign_contract,
        max(case when eos.name = 'sign_contract' and eos.status = 'done' then coalesce(st.created_at, eos.ended_at) end)
            as step_sign_contract_completed_at,
        max(case when eos.name = 'sign_up' then eos.status end) as step_sign_up,
        min(case when eos.name = 'sign_up' and eos.status = 'done' then eos.created_at end) as step_signup_at,
        max(case when eos.name = 'sign_up' and eos.status = 'done' then coalesce(st.created_at, eos.ended_at) end) as step_sign_up_completed_at,
        max(case when eos.name = 'signing_bonus' then eos.status end) as step_signing_bonus,
        max(case when eos.name = 'signing_bonus' and eos.status = 'done' then coalesce(st.created_at, eos.ended_at) end)
            as step_signing_bonus_completed_at,
        max(case when eos.name = 'verify_your_identity' then eos.status end) as step_verify_your_identity,
        max(case when eos.name = 'verify_your_identity' and eos.status = 'done' then coalesce(st.created_at, eos.ended_at) end)
            as step_verify_your_identity_completed_at
    from {{ ref('stg_deel_public__employee_onboarding_steps') }} as eos
        left join {{ ref('stg_deel_public__employee_onboarding_steps_statuses') }} as st
            on
                eos.employee_onboarding_step_id = st.employee_onboarding_step_id
                and st.status = 'done'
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
    from {{ ref('int_eor_contract_requirements') }}
    group by 1, 2
),

-- To do: Source from new deposits table/s
eor_contract_accruing_deposits as (
    select
        ec.eor_contract_id,
        min(i.created_at) as first_acrrual_deposit_created_at,
        min(i.paid_at) as first_acrrual_deposit_paid_at,
        count(*) as count_accrual_deposits,
        sum(hr.total) as total_acrrual_deposit_paid,
        sum(hr.total / i.fx_rate) as total_acrrual_deposit_paid_usd
    from
        {{ ref('stg_deel_public__eor_contracts') }} as ec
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
        sp.eor_contract_id,
        count(*) as total_active_payslips,
        sum(iff(sp.payslip_status = 'pending_approval', 1, 0)) as total_active_payslips_pending_approval,
        sum(iff(sp.payslip_status = 'approved', 1, 0)) as total_active_payslips_approved
    from {{ ref('stg_deel_public__payslips') }} as sp
        left join {{ ref('stg_deel_employment__payroll_events') }} as pe
            on sp.payroll_event_external_id = pe.payroll_event_id
    where
        current_date() between pe.cycle_start_date and pe.cycle_end_date
    group by 1
),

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

redline_request as (
    select
        eor_contract_id,
        min(created_at) as first_redline_requested_at,
        count(redline_request_id) as redline_request_count
    from {{ ref('int_eor_redline_requests') }}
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

time_tracking as (

    select
        contract_id,
        max(is_hourly) as is_hourly -- Should only have 1 value per contract, but the group by enforces uniqueness
    from {{ ref('int_deel_time_tracking') }}
    group by 1

),

ammendments_count as (
    select
        ch.contract_id,
        count(*) as ammendments_count
    from {{ ref('fact_contract_statuses_history') }} as ch
    where ch.is_quote_ammendment = 1
    group by 1
),

job_scope_updates as (

    select distinct eor_contract_id
    from {{ ref('stg_deel_public__eor_contract_job_scope_update_overview') }}
    where
        old_job_description != new_job_description
        or old_job_title != new_job_title

),

job_scope_templates as (

    select distinct
        trim(title) as title,
        trim(content) as content
    from {{ ref('stg_deel_public__scopes') }}
    where
        profile_id is null -- Job scope is from a template if profile_id and team_id are both null
        and team_id is null

),

monthly_allowances as (

    select
        eor_sow_id,
        sum(case when is_recurring then value end) as total_monthly_allowance,
        sum(case when not is_recurring then value end) as total_non_recurring_allowance,
        listagg(distinct description, ', ') as allowance_descriptions
    from {{ ref('stg_deel_eor_experience__fixed_adjustments') }}
    group by 1

),

-- For this CTE, order columns by source or business area.
final as (
    select

        -- Primary & Secondary IDs
        ec.eor_contract_id,
        es.eor_sow_id as active_eor_sow_id,
        ec.contract_id,
        c.contract_oid,
        ec.employee_contract_id,
        empc.contract_oid as employee_contract_oid,
        ec.employee_profile_id,
        ec.eor_id,
        org.organization_id,
        eor_org_ref.team_id,
        c.client_legal_entity_id,

        -- EOR flags
        eors.is_internal,
        eors.eor_name,
        eors.eor_type,
        case
            when eors.eor_type = 'deel' then 0
            when eors.eor_type = 'partner' then 1
            when eors.eor_type = 'affiliate' then 2
            when eors.eor_type = 'exclusivity' then 3
        end as eor_type_order,

        -- Creation/Modification Timestamps
        ec.created_at,
        ec.updated_at as eor_contract_updated_at,
        coalesce(ec.quote_requested_at, ec.created_at, c.created_at) as quote_requested_at_final,
        ec.resubmitted_at,

        -- URLs
        c.admin_dash_link as contract_admin_dash_link,
        empc.admin_dash_link as employee_contract_admin_dash_link,

        -- Organization Data
        org.name as organization_name,
        org.eor_early_invoice_currency,
        org.eor_early_invoice_enabled_at,
        org.is_early_invoice_in_contract_currency,

        -- Country Data
        ec.employment_country,
        case
            when ec.employment_country = eors.country and eors.is_deel = 'true' then 1
            else 0
        end as is_deel_covered_country, -- Double-check this logic
        countries.name as employment_country_name,
        countries.deel_region,
        case
            when
                ec.employment_country in ('US', 'CA')
                then
                    coalesce(
                        ec.employment_state,
                        emp.company_data['personal']['province']::varchar,
                        emp.company_data['province']::varchar,
                        emp.company_data['state']::varchar,
                        emp.company_data['personal']['state']::varchar
                    )
            else ec.employment_state
        end as employment_state_final,
        case
            when employment_state_final = 'ON' then 'Ontario'
            when employment_state_final = 'QC' then 'Quebec'
            when employment_state_final = 'NS' then 'Nova Scotia'
            when employment_state_final = 'NB' then 'New Brunswick'
            when employment_state_final = 'MB' then 'Manitoba'
            when employment_state_final = 'BC' then 'British Columbia'
            when employment_state_final = 'PE' then 'Prince Edward Island'
            when employment_state_final = 'SK' then 'Saskatchewan'
            when employment_state_final = 'AB' then 'Alberta'
            when employment_state_final = 'NL' then 'Newfoundland and Labrador'
            else employment_state_final
        end as employment_state_name,
        ec.country_data_version_id,

        -- Quote Data
        ec.quote_rejection_reason,
        quote_rejection_logs.rejection_type as first_rejection_type,
        quote_rejection_logs.rejection_reason as first_rejection_reason,
        quote_rejection_logs.rejection_message as first_rejection_message,
        quote_rejection_logs.created_at as first_rejection_at,
        ec.quote_responded_at,
        cae.quote_sent_to_client_at,
        case
            when datediff(millisecond, quote_requested_at_final, coalesce(ec.quote_responded_at, c.contractor_signed_at)) > 0
                then datediff(minute, quote_requested_at_final, coalesce(ec.quote_responded_at, c.contractor_signed_at))
        end as time_to_quote_responded_minutes,
        datediff(hour, quote_requested_at_final, cae.quote_sent_to_client_at) as time_from_quote_request_to_quote_send_to_client_hours,
        ecc.supports_automatic_quote_generation,

        -- Important Contract Date Parameters
        convert_timezone(
            c.timezone,
            coalesce(es.start_date, ec.start_date)
        ) as start_date,  -- ec.start_date subset of es.start_date
        convert_timezone(
            c.timezone,
            es.late_start_date
        ) as late_start_date,
        coalesce(late_start_date, es.start_date, ec.start_date) as actual_start_date,
        to_char(actual_start_date, 'DD-MM-YYYY') as actual_start_date_dd_mm_yyyy,

        dateadd(day, es.probation_period, actual_start_date) as end_of_probation_period,
        es.end_date as sow_end_date,
        epd.eor_expected_pay_date,
        es.end_date is not null as is_definite_contract,
        coalesce(c.completion_date, ted.end_date, es.end_date) as contract_end_date,
        contract_end_date as benefit_reporting_end_date, -- Duplicated for understandability
        ec.exclusivity_end,
        ec.seniority_date,

        --Contract Signature Timestamps
        c.contractor_signed_at as deel_sign_sow_at,
        c.client_signed_at as client_sign_sow_at,
        empc.contractor_signed_at as employee_sign_ea_at,
        empc.client_signed_at as deel_countersign_ea_at,
        iff(
            c.client_signed_at is not null
            and c.contractor_signed_at is not null
            and empc.client_signed_at is not null
            and empc.contractor_signed_at is not null,
            true, false
        ) as is_fully_countersigned,
        case
            when datediff('day', ec.created_at, current_date()) > 30 then ' 30 days +'
            else to_char(ec.created_at, 'yyyy-mm-dd')
        end as created_date_category,
        empc.additional_information_reviewed_at,
        datediff(hours, c.client_signed_at, empc.client_signed_at) as time_to_onboard_employee_hours,
        datediff(days, c.client_signed_at, empc.client_signed_at) as time_to_onboard_employee_days,
        case
            when datediff(millisecond, empc.contractor_signed_at, empc.client_signed_at) >= 0 then
                datediff(minute, empc.contractor_signed_at, empc.client_signed_at)
        end as time_employee_signs_ea_to_client_signs_ea_minutes,
        case
            when datediff(millisecond, quote_requested_at_final, empc.client_signed_at) > 0 then
                datediff(hour, quote_requested_at_final, empc.client_signed_at)
        end as time_quote_requested_to_ea_sign_by_both_parties_hours,
        case
            when datediff(millisecond, quote_requested_at_final, empc.client_signed_at) > 0 then
                datediff(day, quote_requested_at_final, empc.client_signed_at)
        end as time_quote_requested_to_ea_sign_by_both_parties_days,
        case
            when datediff(millisecond, quote_requested_at_final, ed.first_deposit_created_at) >= 0 then
                datediff(hour, quote_requested_at_final, ed.first_deposit_created_at)
        end as time_quote_requested_to_deposit_created_hours,
        case
            when datediff(millisecond, ed.first_deposit_paid_at, empc.client_signed_at) > 0 then
                datediff(hour, ed.first_deposit_paid_at, empc.client_signed_at)
        end as time_deposit_paid_to_ea_sign_by_both_parties_hours,

        -- Main Contract Data
        c.status,
        c.currency as currency,
        c.timezone,
        c.effective_date as contract_effective_date,
        ec.first_month_employer_cost,
        ec.first_month_salary,
        ec.signing_bonus,
        ec.signing_bonus is not null as has_signing_bonus,
        round(iff(c.currency ilike 'USD%', ec.signing_bonus, ec.signing_bonus / cfpa.fx_rate)) as signing_bonus_usd,
        ec.deposit_months,
        ec.refund_client_method_id,
        ec.number_of_dependents_on_plan,
        ec.has_work_visa,
        ec.quote,
        ec.is_ea_review_enabled,
        ec.ea_client_reviewed_at,
        ec.ea_request_changes_reason,
        ec.is_fx_contract,
        ec.is_auto_quote_validation_passed,
        ec.ending_type,
        ec.ending_additional_info['reason']::string as ending_info_reason,
        ec.ending_additional_info,
        ec.ending_approval_status,
        ec.ending_approved_at,
        ec.end_date_confirmed_at,
        ec.ending_documents_confirmed_at,
        ec.ending_final_payment_confirmed_at,
        ec.registered_by_icp as is_registered_by_icp,
        ec.registered_by_icp_at,
        ec.was_migrated_to_gp,
        ec.migrated_to_gp_at,
        ec.payroll_eligible as is_payroll_eligible,
        ec.cancellation_reason,
        ec.cancellation_message,
        ec.is_employee_onboarding_delayed,
        empc.contractor_signed_at is not null as is_onboarding_solved,

        ec.is_early_invoice_enabled,
        tt.is_hourly,
        case
            when ted.status = 'CANCELLED' then null
            when es.end_date < current_date() then coalesce(ted.end_date, es.end_date)
            else coalesce(ted.end_date, c.completed_at)
        end as salary_end_date,
        coalesce(ted.end_date, es.end_date) as contract_anticipated_or_realized_end_date,
        empc.data['invitationSentDate']::datetime as invitation_sent_at,

        -- SOW Data
        es.effective_date as sow_effective_date,
        es.status as sow_status,
        es.is_initial as sow_is_initial,
        es.amendment_type as sow_amendment_type,
        es.scope,
        trim(es.job_title) as job_title,
        es.employee_legal_name,
        es.employee_email,
        es.employee_address,
        es.employee_nationality,
        es.employee_nationality != ec.employment_country as is_employment_country_different_from_nationality,
        es.employee_personal_id,
        es.employment_type,
        es.employee_qualification,
        es.time_off_type,
        es.sent_to_client_at,
        es.sent_to_employee_at,
        es.employer_cost,
        es.salary,
        replace(replace(round(es.salary, 2)::text, '.', ''), ',', '') as salary_number_2dp,
        round(iff(c.currency ilike 'USD%', es.salary, es.salary / cfpa.fx_rate)) as salary_usd,
        es.variable,
        es.variable is not null as has_variable_compensation,
        es.annual_variable_compensation,
        es.organization_type,
        es.holidays_type,
        es.probation_period_type,
        es.probation_period,
        es.probation_period is not null as has_probation_period,
        round(
            coalesce(
                es.eor_management_fee_usd, es.management_fee_usd, iff(c.currency ilike 'USD%', es.management_fee, es.management_fee / cfpa.fx_rate)
            )
        ) as management_fee_usd,
        coalesce(es.eor_management_fee, es.management_fee) as management_fee,
        es.health_benefit,
        convert_timezone(
            c.timezone,
            sow_effective_date
        ) as salary_effective_timezone,
        iff(salary_effective_timezone < actual_start_date, actual_start_date, salary_effective_timezone) as salary_effective_at,
        ec.is_consultant_contract,
        aco.ammendments_count,
        case
            when es.amended_items ilike '%startdate%'
                then convert_timezone(c.timezone, es.start_date)
        end as amended_start_timezone,

        -- MSA Data
        msa.msa_template_name,
        msa.msa_has_attachment,
        msa.msa_effective_date,
        msa.msa_deel_signed_at,
        msa.msa_client_signed_at,
        msa.is_offboarding_fee_required,
        case
            when datediff(millisecond, coalesce(ec.quote_responded_at, c.contractor_signed_at), c.client_signed_at) > 0 then
                datediff(hour, coalesce(ec.quote_responded_at, c.contractor_signed_at), c.client_signed_at)
        end as time_quote_responded_to_client_signs_msa_hours,

        -- Employee Onboarding Steps
        pos.step_additional_details,
        pos.step_bank_details,
        pos.step_compliance_docs,
        pos.step_deposit,
        pos.step_sexual_harassment_training,
        pos.step_sign_contract,
        pos.step_sign_up,
        pos.step_signup_at,
        pos.step_signing_bonus,
        pos.step_verify_your_identity,

        pos.step_additional_details_completed_at,
        pos.step_bank_details_completed_at,
        pos.step_compliance_docs_completed_at,
        pos.step_deposit_completed_at,
        pos.step_sexual_harassment_training_completed_at,
        pos.step_sign_contract_completed_at,
        pos.step_sign_up_completed_at,
        pos.step_signing_bonus_completed_at,
        pos.step_verify_your_identity_completed_at,

        -- Adjustment Requests
        iff(eoradj.adjustments_needing_approval > 0, true, false) as has_adjs_to_approve,
        iff(eoradj.has_fixed_adjustment_from_quote_flow > 0, true, false) as has_fixed_adjustment_from_quote_flow,

        -- Termination End Date
        ted.created_at as termination_requested_at,
        iff(ted.status = 'COMPLETED', ted.end_date::timestamp_ntz, null) as termination_completed_end_date,
        iff(ted.status = 'COMPLETED', ted.end_date::timestamp_ntz - interval '6 months' + interval '1 day' < actual_start_date::timestamp_ntz, null)
            as is_tenure_shorter_than_6_months,

        -- Final Payments
        iff(efp.eor_contract_id is null, false, true) as is_final_invoice_paid, --Note: This column has not been used. Consider deprecating

        -- Mobility Management Fee
        sub.contract_oid is not null as has_mobility_management_fee_subscription,

        -- Proof of Work
        coalesce(
            case
                when powm.status = 'APPROVED' and powm.expiration_date is not null then 'APPROVED WITH EXPIRATION'
                when powm.status = 'APPROVED' and powm.expiration_date is null then 'APPROVED WITHOUT EXPIRATION'
                else powm.status
            end,
            case
                when pow.pow_status = 'APPROVED' and pow.pow_expiration_date is not null then 'APPROVED WITH EXPIRATION'
                when pow.pow_status = 'APPROVED' and pow.pow_expiration_date is null then 'APPROVED WITHOUT EXPIRATION'
                else pow.pow_status
            end,
            case
                when ec.proof_of_work_status = 'accepted_with_expiration' then 'APPROVED WITH EXPIRATION'
                when ec.proof_of_work_status = 'accepted_without_expiration' then 'APPROVED WITHOUT EXPIRATION'
                when ec.proof_of_work_status = 'not_reviewed' then 'AWAITING_EX_REVIEW'
                else ec.proof_of_work_status
            end
        ) as proof_of_work_status,
        coalesce(powm.expiration_date, pow.pow_expiration_date, ec.proof_of_work_expiration_date) as proof_of_work_expiration_date,


        -- Deposit fields
        ed.first_deposit_created_at,
        ed.first_deposit_due_at,
        ed.first_deposit_paid_at,
        ed.count_deposits,
        ed.total_deposit_paid,
        ed.total_deposit_paid_usd,
        case
            when datediff(minute, c.client_signed_at, ed.first_deposit_paid_at) >= 0 then
                datediff(minute, c.client_signed_at, ed.first_deposit_paid_at)
        end as time_client_signs_msa_to_deposit_paid_minutes,

        -- Rev fields
        erev.eor_management_commission,
        erev.pay_day,

        -- Severance Accruals fields
        sa.amount_paid as severance_accrual_amount_paid,
        sa.total_amount as severance_accrual_total_amount,
        sa.status as severance_accrual_status,
        sa.paid_months as severance_accrual_paid_months,
        sa.total_months as severance_accrual_total_months,

        -- Bank Info
        hubi.bank_info_updated_at,
        hubi.bank_info_payload,
        hubi.bank_info_payload is not null as has_up_to_date_bank_info,

        -- Contract Requirement Aggregates
        crs.total_requirements,
        crs.total_non_optional_requirements,
        crs.total_uploaded_files,
        crs.total_non_optional_uploaded_files,
        crs.total_missing_files,
        crs.total_non_optional_missing_files,
        crs.total_non_optional_missing_files > 0 as has_nonoptional_missing_contract_requirements,

        -- Accruing Deposits
        ecad.total_acrrual_deposit_paid,
        ecad.total_acrrual_deposit_paid_usd,

        -- Active Payroll
        case
            when aproll.eor_contract_id is not null then 1
            else 0
        end as is_active_payroll,

        -- Active Payslips
        apslip.total_active_payslips,
        apslip.total_active_payslips > 0 as is_active_payslip,
        apslip.total_active_payslips_pending_approval,
        apslip.total_active_payslips_approved,

        -- Invoice Latest Updates
        case
            when date_part('day', invup.latest_invoice_updated_at) >= 15 then true
            when date_part('day', invup.latest_invoice_updated_at) < 15 then false
        end as invoice_updated_after_15th,
        case
            when date_part('day', invup.latest_invoice_updated_at) >= 25 then true
            when date_part('day', invup.latest_invoice_updated_at) < 25 then false
        end as invoice_updated_after_25th,

        -- Profile Notes
        opn.last_onhold_note_created_at,
        iff(opn.last_onhold_note_created_at is null, false, true) as is_ex_onhold,
        lpn.last_profile_note_created_at,

        -- Redline Request Fields
        rr.eor_contract_id is not null as has_redline_request,
        rr.first_redline_requested_at,
        rr.redline_request_count,

        -- Hiring Objectives Fields
        ho.hiring_objective,
        ho.hiring_objective_details,

        -- Update Timestamps
        c.updated_at as contract_updated_at,
        es.updated_at as sow_updated_at,
        emp.updated_at as employee_profile_updated_at,

        -- I9 Fields
        iff(actual_start_date::date >= '2023-08-01'::date, true, false) as is_new_i9_process,
        case
            when ec.employment_country = 'US' and is_new_i9_process = 'no' and i9_2.status != 'approved' or i9_2.status is null
                then '2023-08-31'::date
            when ec.employment_country = 'US' and is_new_i9_process = 'yes' and i9_2.status != 'approved' or i9_2.status is null
                then dateadd('day', 3, actual_start_date::date)
        end as i9_deadline,
        iff(ec.employment_country = 'US', datediff('hour', current_timestamp(), i9_deadline) / 24, null) as i9_days_left_before_deadline,
        iff(i9_2.status = 'approved', true, false) as is_i9_section_2_approved,

        -- Benefit Fields
        coalesce(actual_start_date, contract_effective_date) as benefit_effective_date,
        c.client_signed_at is not null
        and c.contractor_signed_at is not null
        and empc.client_signed_at is not null
        and empc.contractor_signed_at is not null
        and c.status in ('in_progress', 'processing_payment', 'completed', 'cancelled', 'user_cancelled') as is_insurer_full_file,

        -- EOR Country Fields
        eorcountry.is_fx_currency_allowed,
        eorcountry.is_ea_wet_ink_signature_required,

        -- EOR Job Scope Updates
        jso.eor_contract_id is not null as was_job_title_or_scope_edited_by_deel_employee,

        -- Boolean: Is EOR Job Scope from a template?
        scopes.title is not null as is_job_scope_and_title_from_template,

        -- Fixed Allowance Fields
        ma.total_monthly_allowance,
        ma.total_non_recurring_allowance,
        ma.allowance_descriptions,

        -- Boolean: Is the EOR Contract probably a fake/test quote?
        coalesce(not is_fully_countersigned and (fake.is_probable_fake_contract or fake.is_manually_reviewed_fake_contract), false)
            as is_probable_fake_quote,

        -- Boolean: Is EOR Contract from a Draft Quote?
        dq.contract_id is not null as is_quote_from_draft

    from
        -- Primary Joins
        {{ ref('stg_deel_public__eor_contracts') }} as ec
        left join {{ ref('int_eors') }} as eors
            on ec.eor_id = eors.eor_id
        left join {{ ref('stg_deel_public_eor__eor_sow') }} as es
            on
                ec.eor_contract_id = es.eor_contract_id
                and es.status = 'active'
        left join {{ ref('stg_deel_public__contract') }} as c
            on ec.contract_id = c.contract_id
        left join {{ ref('stg_deel_public__contract') }} as empc
            on ec.employee_contract_id = empc.contract_id
        left join {{ ref('int_eor_contract_org_referential') }} as eor_org_ref
            on ec.eor_contract_id = eor_org_ref.eor_contract_id
        left join {{ ref('stg_deel_public__organizations') }} as org
            on eor_org_ref.organization_id = org.organization_id
        left join {{ ref('stg_deel_public__profile') }} as con
            on c.contractor_profile_id = con.profile_id
        left join {{ ref('stg_deel_public__profile') }} as emp
            on ec.employee_profile_id = emp.profile_id
        left join {{ ref('countries') }} as countries
            on ec.employment_country = countries.alpha_2

        -- Other Joins
        left join quote_rejection_logs
            on ec.eor_contract_id = quote_rejection_logs.eor_contract_id
        left join employee_cost_country as ecc
            on ec.employment_country = ecc.country_code
        left join contract_action_events as cae
            on ec.contract_id = cae.contract_id
        left join {{ ref('int_contract_msa') }} as msa
            on ec.contract_id = msa.contract_id
        left join conversion_for_pricing_amount as cfpa
            on c.currency = cfpa.to_currency
        left join grouped_deposits as ed
            on ec.eor_contract_id = ed.eor_contract_id
        left join {{ ref('int_eor_management_commissions') }} as erev
            on ec.eor_contract_id = erev.eor_contract_id
        left join proof_of_work_details as pow
            on ec.employee_profile_id = pow.profile_id and ec.employment_country = pow.country
        left join proof_of_work_details_mobility as powm
            on ec.contract_id = powm.contract_id
        left join eor_final_payments as efp
            on ec.eor_contract_id = efp.eor_contract_id
        left join severance_accruals as sa
            on ec.eor_contract_id = sa.eor_contract_id
        left join {{ ref('int_eor_expected_pay_dates') }} as epd
            on ec.eor_id = epd.eor_id
        left join termination_end_date as ted
            on ec.eor_contract_id = ted.eor_contract_id
        left join pivoted_onboarding_steps as pos
            on ec.eor_contract_id = pos.eor_contract_id
        left join eor_adjustments as eoradj
            on ec.eor_contract_id = eoradj.eor_contract_id
        left join contract_requirements_summary as crs
            on ec.eor_contract_id = crs.eor_contract_id
        left join eor_contract_accruing_deposits as ecad
            on ec.eor_contract_id = ecad.eor_contract_id
        left join active_payroll as aproll
            on ec.eor_contract_id = aproll.eor_contract_id
        left join active_payslips as apslip
            on ec.eor_contract_id = apslip.eor_contract_id
        left join invoices_updated as invup
            on ec.eor_contract_id = invup.eor_contract_id
        left join onhold_profile_notes as opn
            on ec.employee_profile_id = opn.profile_id
        left join {{ ref('stg_deel_mobility__subscriptions') }} as sub
            on c.contract_oid = sub.contract_oid
        left join has_uptodate_bank_info as hubi
            on ec.employee_profile_id = hubi.employee_profile_id
        left join last_profile_note as lpn
            on ec.employee_profile_id = lpn.profile_id
        left join redline_request as rr
            on ec.eor_contract_id = rr.eor_contract_id
        left join time_tracking as tt
            on ec.contract_id = tt.contract_id
        left join {{ ref('stg_deel_public__eor_contract_hiring_objectives') }} as ho
            on ec.eor_contract_id = ho.eor_contract_id
        left join ammendments_count as aco
            on ec.contract_id = aco.contract_id
        left join {{ ref('stg_deel_public__i9_sections_2') }} as i9_2
            on ec.employee_contract_id = i9_2.contract_id
        left join {{ ref('int_eor_country_data') }} as eorcountry
            on ec.country_data_version_id = eorcountry.country_data_id
        left join job_scope_updates as jso
            on ec.eor_contract_id = jso.eor_contract_id
        left join job_scope_templates as scopes
            on
                trim(es.job_title) = scopes.title
                and trim(es.scope) = scopes.content
        left join monthly_allowances as ma
            on es.eor_sow_id = ma.eor_sow_id
        left join {{ ref('int_fake_contract_flags') }} as fake
            on ec.contract_id = fake.contract_id
        left join {{ ref('stg_deel_public__draft_quotes') }} as dq
            on ec.contract_id = dq.contract_id
        where {{ filter_out_test_data(contract_id_field = 'ec.contract_id') }} --noqa
        and {{ filter_out_test_data(contract_id_field = 'ec.employee_contract_id') }} --noqa
)

-- Order columns by type

select

    -- IDs
    eor_contract_id,
    active_eor_sow_id,
    contract_id,
    contract_oid,
    employee_contract_id,
    employee_contract_oid,
    employee_profile_id,
    eor_id,
    organization_id,
    team_id,
    client_legal_entity_id,
    country_data_version_id,
    refund_client_method_id,
    employee_personal_id,

    -- Strings
    status,
    currency,
    timezone,
    eor_name,
    eor_type,
    eor_type_order,
    contract_admin_dash_link,
    employee_contract_admin_dash_link,
    organization_name,
    eor_early_invoice_currency,
    employment_country,
    employment_country_name,
    deel_region,
    employment_state_final as employment_state,
    employment_state_name,
    quote_rejection_reason,
    first_rejection_type,
    first_rejection_reason,
    first_rejection_message,
    created_date_category,
    quote,
    ea_request_changes_reason,
    ending_type,
    ending_info_reason,
    ending_approval_status,
    cancellation_reason,
    cancellation_message,
    sow_status,
    sow_amendment_type,
    scope,
    job_title,
    employee_legal_name,
    employee_email,
    employee_address,
    employee_nationality,
    employment_type,
    employee_qualification,
    time_off_type,
    variable,
    organization_type,
    holidays_type,
    probation_period_type,
    salary_effective_timezone,
    msa_template_name,
    step_additional_details,
    step_bank_details,
    step_compliance_docs,
    step_deposit,
    step_sexual_harassment_training,
    step_sign_contract,
    step_sign_up,
    step_signing_bonus,
    step_verify_your_identity,
    step_additional_details_completed_at,
    step_bank_details_completed_at,
    step_compliance_docs_completed_at,
    step_deposit_completed_at,
    step_sexual_harassment_training_completed_at,
    step_sign_contract_completed_at,
    step_sign_up_completed_at,
    step_signing_bonus_completed_at,
    step_verify_your_identity_completed_at,
    proof_of_work_status,
    severance_accrual_status,
    hiring_objective,
    hiring_objective_details,
    allowance_descriptions,

    -- Numerics
    first_month_employer_cost,
    first_month_salary,
    signing_bonus,
    signing_bonus_usd,
    deposit_months,
    number_of_dependents_on_plan,
    employer_cost,
    salary,
    salary_number_2dp,
    salary_usd,
    annual_variable_compensation,
    probation_period,
    management_fee,
    management_fee_usd,
    health_benefit,
    count_deposits,
    total_deposit_paid,
    total_deposit_paid_usd,
    eor_management_commission,
    pay_day,
    severance_accrual_amount_paid,
    severance_accrual_total_amount,
    severance_accrual_paid_months,
    severance_accrual_total_months,
    total_requirements,
    total_non_optional_requirements,
    total_uploaded_files,
    total_non_optional_uploaded_files,
    total_missing_files,
    total_non_optional_missing_files,
    total_acrrual_deposit_paid,
    total_acrrual_deposit_paid_usd,
    total_active_payslips,
    total_active_payslips_pending_approval,
    total_active_payslips_approved,
    redline_request_count,
    ammendments_count,
    i9_days_left_before_deadline,
    time_to_quote_responded_minutes,
    time_to_onboard_employee_hours,
    time_to_onboard_employee_days,
    time_quote_responded_to_client_signs_msa_hours,
    time_client_signs_msa_to_deposit_paid_minutes,
    time_employee_signs_ea_to_client_signs_ea_minutes,
    time_quote_requested_to_ea_sign_by_both_parties_hours,
    time_quote_requested_to_ea_sign_by_both_parties_days,
    time_from_quote_request_to_quote_send_to_client_hours,
    time_quote_requested_to_deposit_created_hours,
    time_deposit_paid_to_ea_sign_by_both_parties_hours,
    total_monthly_allowance,
    total_non_recurring_allowance,

    -- Booleans
    is_internal,
    supports_automatic_quote_generation,
    is_definite_contract,
    is_fully_countersigned,
    has_signing_bonus,
    has_work_visa,
    is_ea_review_enabled,
    is_fx_contract,
    is_auto_quote_validation_passed,
    is_registered_by_icp,
    was_migrated_to_gp,
    is_payroll_eligible,
    is_employee_onboarding_delayed,
    sow_is_initial,
    has_variable_compensation,
    has_probation_period,
    msa_has_attachment,
    is_offboarding_fee_required,
    is_fx_currency_allowed,
    is_ea_wet_ink_signature_required,
    has_adjs_to_approve,
    has_fixed_adjustment_from_quote_flow,
    is_tenure_shorter_than_6_months,
    is_final_invoice_paid,
    has_mobility_management_fee_subscription,
    is_deel_covered_country,
    is_active_payroll,
    is_active_payslip,
    invoice_updated_after_15th,
    invoice_updated_after_25th,
    is_ex_onhold,
    has_redline_request,
    is_early_invoice_enabled,
    is_hourly,
    is_consultant_contract,
    is_insurer_full_file,
    is_employment_country_different_from_nationality,
    has_up_to_date_bank_info,
    has_nonoptional_missing_contract_requirements,
    is_i9_section_2_approved,
    is_onboarding_solved,
    was_job_title_or_scope_edited_by_deel_employee,
    is_early_invoice_in_contract_currency,
    is_job_scope_and_title_from_template,
    is_probable_fake_quote,
    is_quote_from_draft,

    -- Dates
    contract_effective_date,
    created_at,
    eor_contract_updated_at,
    contract_updated_at,
    sow_updated_at,
    employee_profile_updated_at,
    quote_requested_at_final as quote_requested_at,
    start_date,
    late_start_date,
    actual_start_date,
    actual_start_date_dd_mm_yyyy,
    end_of_probation_period,
    sow_end_date,
    contract_end_date,
    eor_expected_pay_date,
    benefit_reporting_end_date,
    exclusivity_end,
    ending_approved_at,
    end_date_confirmed_at,
    ending_documents_confirmed_at,
    ending_final_payment_confirmed_at,
    sow_effective_date,
    msa_effective_date,
    termination_completed_end_date,
    proof_of_work_expiration_date,
    benefit_effective_date,
    i9_deadline,
    contract_anticipated_or_realized_end_date,
    salary_end_date,
    seniority_date,

    -- Timestamps
    invitation_sent_at,
    first_rejection_at,
    quote_responded_at,
    quote_sent_to_client_at,
    deel_sign_sow_at,
    client_sign_sow_at,
    employee_sign_ea_at,
    deel_countersign_ea_at,
    additional_information_reviewed_at,
    ea_client_reviewed_at,
    registered_by_icp_at,
    sent_to_client_at,
    sent_to_employee_at,
    salary_effective_at,
    msa_deel_signed_at,
    msa_client_signed_at,
    step_signup_at,
    eor_early_invoice_enabled_at,
    first_deposit_created_at,
    first_deposit_due_at,
    first_deposit_paid_at,
    termination_requested_at,
    bank_info_updated_at,
    last_onhold_note_created_at,
    last_profile_note_created_at,
    first_redline_requested_at,
    migrated_to_gp_at,
    amended_start_timezone,
    resubmitted_at,


    -- Semi Structured Data
    ending_additional_info,
    bank_info_payload

from final
