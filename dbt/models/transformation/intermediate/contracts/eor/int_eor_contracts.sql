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
        inner join {{ ref('int_child_invoices') }} as i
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
        inner join {{ ref('int_child_invoices') }} as i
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

cancelled_terminations as (

    select
        eor_contract_id,
        count(*) as count_cancelled_terminations
    from {{ ref('stg_deel_eor_experience__termination_flows') }}
    where status = 'CANCELLED'
    group by 1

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
        sum(hr.total / i.conversion_rate) as total_acrrual_deposit_paid_usd
    from
        {{ ref('stg_deel_public__eor_contracts') }} as ec
        inner join {{ ref('stg_deel_public__hourly_report') }} as hr
            on
                ec.contract_id = hr.contract_id
                and hr.status = 'paid'
                and (hr.type = 'deposit' or hr.description ilike '%Accrued Severance Deposit%')
        inner join {{ ref('int_child_invoices') }} as i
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

child_invoices_and_credit_notes as (
    {{ dbt_utils.union_relations([ ref('int_child_invoices'), ref('int_credit_notes') ]) }} --noqa
),

invoices_updated as (
    select
        ec.eor_contract_id,
        max(i.updated_at) as latest_invoice_updated_at
    from
        child_invoices_and_credit_notes as i
        inner join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on i.contract_id = ec.contract_id
    group by 1
),

/*
    The next CTE is to push the logic from fact_profile_notes to int_eor_contracts
        to remove reference from int to mart model
    The CTE should be moved to an int model combining with stg_deel_admin__profile_notes
 */

fact_profile_notes as (
    select
        p.id,
        p.profileid as profile_id,
        p.createdat as created_at,
        k.value['reporterId']::varchar as reporter_id,
        (k.value['timestamp']::varchar)::timestamp as modified_at,
        k.value['text']::varchar as note_text,
        iff(check_json(k.value['text']::varchar) is null, parse_json(k.value['text']::varchar), null)['reason']::varchar as ex_reason,
        iff(check_json(k.value['text']::varchar) is null, parse_json(k.value['text']::varchar), null)['tag']::varchar as ex_tag,
        try_cast(iff(
            check_json(k.value['text']::varchar) is null,
            parse_json(k.value['text']::varchar),
            null
        )['required_action_date']::text as date) as ex_required_action_date,
        rank() over (partition by profile_id, ex_tag order by modified_at desc) as ex_rank --noqa
    from {{ source('deel_admin', 'profilenotes') }} as p,
    lateral flatten(p."VALUES") k --noqa
    where k.value['timestamp']::varchar != '${NOW()}'
    qualify modified_at = max(modified_at) over (partition by p.id)
),

onhold_profile_notes as (
    select
        pn.profile_id,
        max(coalesce(pn.modified_at, pn.created_at)) as last_onhold_note_created_at
    from fact_profile_notes as pn
    where pn.ex_tag = 'ex_onhold'
    group by 1
),

last_profile_note as (
    select
        pn.profile_id,
        max(coalesce(pn.modified_at, pn.created_at)) as last_profile_note_created_at
    from fact_profile_notes as pn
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

ammendments_count as (
    select
        ch.contract_id,
        count(*) as ammendments_count
    from {{ ref('int_contract_statuses_history') }} as ch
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
        listagg(distinct description, ', ') within group (order by description) as allowance_descriptions
    from {{ ref('stg_deel_eor_experience__fixed_adjustments') }}
    group by 1

),

cost_calculator_usage as (

    select
        contract_oid,
        min(case when event_type = 'Offboarding Calculator - Calculate Cost' then event_at end) as first_offboarding_calculator_usage_at,
        min(case when event_type = 'Offboarding Assistant - Request End Contract' then event_at end) as first_used_offboarding_assistant_to_end_contract_at,
    from {{ ref('int_amplitude_events') }}
    where event_type in
    ('Offboarding Calculator - Calculate Cost',
     'Offboarding Assistant - Request End Contract')
    group by 1

),

mobility_flags as (

    select
        contract_id,
        boolor_agg(mobility_revenue_usd > '0') as has_mobility_revenue,
        boolor_agg(mobility_management_fee_usd > '0') as has_mobility_management_fee_revenue
    from {{ ref('int_eor_revenues') }}
    group by 1

),

benefits_flags as (

    select
        contract_id,
        boolor_agg(client_selected_provider_id is not null and benefit_type = 'HEALTHCARE') as is_healthcare_benefit_offered,
        boolor_agg(client_selected_provider_id is not null and benefit_type = 'LIFE_INSURANCE') as is_life_benefit_offered,
        boolor_agg(client_selected_provider_id is not null and benefit_type = 'PENSION') as is_pension_benefit_offered,
        boolor_agg(client_selected_provider_id is not null and benefit_type = 'MEAL_VOUCHER') as is_meal_voucher_offered,
        boolor_agg(client_selected_provider_id is not null and benefit_type = 'FERTILITY') as is_fertility_benefit_offered,
        boolor_agg(client_selected_provider_id is not null and benefit_type = 'MENTAL_HEALTH') as is_mental_health_benefit_offered,
        boolor_agg(status = 'ENROLLED' and benefit_type = 'HEALTHCARE') as is_enrolled_to_healthcare_benefit,
        boolor_agg(status = 'ENROLLED' and benefit_type = 'LIFE_INSURANCE') as is_enrolled_to_life_benefit,
        boolor_agg(status = 'ENROLLED' and benefit_type = 'PENSION') as is_enrolled_to_pension_benefit,
        boolor_agg(status = 'ENROLLED' and benefit_type = 'MEAL_VOUCHER') as is_enrolled_to_meal_voucher_benefit,
        boolor_agg(status = 'ENROLLED' and benefit_type = 'FERTILITY') as is_enrolled_to_fertility_benefit,
        boolor_agg(status = 'ENROLLED' and benefit_type = 'MENTAL_HEALTH') as is_enrolled_to_mental_health_benefit,
        boolor_agg(is_benefit_mandatory = true and benefit_type = 'HEALTHCARE') as is_healthcare_benefit_mandatory,
        boolor_agg(is_benefit_mandatory = true and benefit_type = 'LIFE_INSURANCE') as is_life_benefit_mandatory,
        boolor_agg(is_benefit_mandatory = true and benefit_type = 'PENSION') as is_pension_benefit_mandatory,
        boolor_agg(is_benefit_mandatory = true and benefit_type = 'MEAL_VOUCHER') as is_meal_voucher_benefit_mandatory,
        boolor_agg(is_benefit_mandatory = true and benefit_type = 'FERTILITY') as is_fertility_benefit_mandatory,
        boolor_agg(is_benefit_mandatory = true and benefit_type = 'MENTAL_HEALTH') as is_mental_health_benefit_mandatory
    from {{ ref('int_ba_benefits') }}
    group by 1
),

-- For this CTE, order columns by source or business area.
final as (
    select

        ec.eor_contract_id,

        -- Fields taken directly from int_contracts
        {{ dbt_utils.star(from=ref('int_contracts'), except=['eor_contract_id', 'current_tags'], relation_alias = 'c') }},

        -- Fields derived from int_contracts fields
        to_char(c.start_date, 'DD-MM-YYYY') as actual_start_date_dd_mm_yyyy,
        coalesce(c.start_date, c.effective_date) as benefit_effective_date,
        c.worker_signed_at is not null as is_onboarding_solved,
        c.worker_citizen_country != c.employment_country as is_employment_country_different_from_nationality,
        c.eor_probation_period is not null as has_probation_period,
        array_cat(
            coalesce(c.current_tags, []),
            coalesce(empc.current_tags, [])
        ) as current_tags,

        -- Secondary IDs
        es.eor_sow_id as active_eor_sow_id,
        ti.template_id as ea_template_id,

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
        coalesce(ec.quote_requested_at, c.created_at) as quote_requested_at_final,
        quote_requested_at_final as quote_requested_at,
        ec.resubmitted_at,

        -- Organization Data
        org.eor_early_invoice_currency,
        org.eor_early_invoice_enabled_at,
        org.is_early_invoice_in_contract_currency,

        -- Country Data
        case
            when c.employment_country = eors.country and eors.is_deel = 'true' then 1
            else 0
        end as is_deel_covered_country, -- Maybe rename this to specify employment country
        case
            when c.employment_state_final = 'ON' then 'Ontario'
            when c.employment_state_final = 'QC' then 'Quebec'
            when c.employment_state_final = 'NS' then 'Nova Scotia'
            when c.employment_state_final = 'NB' then 'New Brunswick'
            when c.employment_state_final = 'MB' then 'Manitoba'
            when c.employment_state_final = 'BC' then 'British Columbia'
            when c.employment_state_final = 'PE' then 'Prince Edward Island'
            when c.employment_state_final = 'SK' then 'Saskatchewan'
            when c.employment_state_final = 'AB' then 'Alberta'
            when c.employment_state_final = 'NL' then 'Newfoundland and Labrador'
            else c.employment_state_final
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
            when datediff(millisecond, quote_requested_at_final, coalesce(ec.quote_responded_at, c.eor_signed_sow_at)) > 0
                then datediff(minute, quote_requested_at_final, coalesce(ec.quote_responded_at, c.eor_signed_sow_at))
        end as time_to_quote_responded_minutes,
        datediff(hour, quote_requested_at_final, cae.quote_sent_to_client_at) as time_from_quote_request_to_quote_send_to_client_hours,
        ecc.supports_automatic_quote_generation,

        -- Important Contract Date Parameters
        convert_timezone(
            c.timezone,
            coalesce(es.start_date, ec.start_date)
        ) as raw_start_date,
        convert_timezone(
            c.timezone,
            es.late_start_date
        ) as late_start_date,

        dateadd(day, es.probation_period, c.start_date) as end_of_probation_period,
        es.end_date as sow_end_date,
        es.end_date is not null as is_definite_contract,
        ec.exclusivity_end,
        ec.seniority_date,

        -- Data Derived from Signature/Onboarding Timestamps
        iff(
            c.eor_signed_sow_at is not null
            and c.client_signed_at is not null
            and c.worker_signed_at is not null
            and c.eor_signed_ea_at is not null,
            true, false
        ) as is_fully_countersigned,
        empc.eor_employee_additional_information_reviewed_at as additional_information_reviewed_at,
        datediff(hours, c.client_signed_at, c.eor_signed_ea_at) as time_to_onboard_employee_hours,
        datediff(days, c.client_signed_at, c.eor_signed_ea_at) as time_to_onboard_employee_days,
        case
            when datediff(millisecond, c.worker_signed_at, c.eor_signed_ea_at) >= 0 then
                datediff(minute, c.worker_signed_at, c.eor_signed_ea_at)
        end as time_employee_signs_ea_to_client_signs_ea_minutes,
        case
            when datediff(millisecond, quote_requested_at_final, c.eor_signed_ea_at) > 0 then
                datediff(hour, quote_requested_at_final, c.eor_signed_ea_at)
        end as time_quote_requested_to_ea_sign_by_both_parties_hours,
        case
            when datediff(millisecond, quote_requested_at_final, c.eor_signed_ea_at) > 0 then
                datediff(day, quote_requested_at_final, c.eor_signed_ea_at)
        end as time_quote_requested_to_ea_sign_by_both_parties_days,
        case
            when datediff(millisecond, quote_requested_at_final, ed.first_deposit_created_at) >= 0 then
                datediff(hour, quote_requested_at_final, ed.first_deposit_created_at)
        end as time_quote_requested_to_deposit_created_hours,
        case
            when datediff(millisecond, ed.first_deposit_paid_at, c.eor_signed_ea_at) > 0 then
                datediff(hour, ed.first_deposit_paid_at, c.eor_signed_ea_at)
        end as time_deposit_paid_to_ea_sign_by_both_parties_hours,

        -- Main EOR-Specific Contract Data
        ec.first_month_employer_cost,
        ec.first_month_salary,
        ec.signing_bonus,
        ec.signing_bonus is not null as has_signing_bonus,
        round(iff(c.compensation_currency ilike 'USD%', ec.signing_bonus, ec.signing_bonus / cfpa.fx_rate)) as signing_bonus_usd,
        ec.deposit_months,
        ec.refund_client_method_id,
        ec.number_of_dependents_on_plan,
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
        ec.origin,
        ec.is_employee_onboarding_delayed,
        ec.is_early_invoice_enabled,
        ec.work_arrangement,
        ec.work_arrangement_description,
        ec.employee_agreement_sent_at,

        -- SOW Data
        es.effective_date as sow_effective_date,
        es.status as sow_status,
        es.is_initial as sow_is_initial,
        es.amendment_type as sow_amendment_type,
        es.scope,
        es.employee_address,
        es.employee_personal_id,
        es.employment_type,
        es.employee_qualification,
        es.time_off_type,
        es.sent_to_client_at,
        es.sent_to_employee_at,
        es.employer_cost,
        es.variable,
        es.variable is not null as has_variable_compensation,
        es.annual_variable_compensation,
        es.organization_type,
        es.holidays_type,
        es.probation_period_type,
        round(
            coalesce(
                es.eor_management_fee_usd,
                es.management_fee_usd,
                iff(c.compensation_currency ilike 'USD%', es.management_fee, es.management_fee / cfpa.fx_rate)
            )
        ) as management_fee_usd,
        coalesce(es.eor_management_fee, es.management_fee) as management_fee,
        es.health_benefit,
        es.work_hours_per_week,
        ec.is_consultant_contract,
        aco.ammendments_count,
        case
            when es.amended_items ilike '%startdate%'
                then convert_timezone(c.timezone, es.start_date)
        end as amended_start_timezone,
        es.job_category,
        es.job_categorisation_validated_by_ai_at,

        -- Employment Terms
        replace(replace(to_decimal(round(iff(
            c.is_hourly_compensation,
            es.salary,
            c.compensation_rate
        ), 2), 38, 2)::text,
        '.', ''), ',', '')
            as compensation_rate_number_2dp,
        convert_timezone(
            c.timezone,
            coalesce(c.compensation_effective_date, sow_effective_date)
        ) as compensation_rate_effective_timezone,

        -- MSA Data
        msa.msa_template_name,
        msa.msa_has_attachment,
        msa.is_offboarding_fee_required,
        case
            when datediff(millisecond, coalesce(ec.quote_responded_at, c.eor_signed_sow_at), c.client_signed_at) > 0 then
                datediff(hour, coalesce(ec.quote_responded_at, c.eor_signed_sow_at), c.client_signed_at)
        end as time_quote_responded_to_client_signs_msa_hours, -- Consider re-doing logic - should use msa_client_signed_at

        -- Employee Onboarding Steps
        onb.additional_details_status as step_additional_details,
        onb.bank_details_status as step_bank_details,
        onb.compliance_docs_status as step_compliance_docs,
        onb.deposit_status as step_deposit,
        onb.sexual_harassment_training_status as step_sexual_harassment_training,
        onb.sign_contract_status as step_sign_contract,
        onb.sign_up_status as step_sign_up,
        onb.signing_bonus_status as step_signing_bonus,
        onb.verify_your_identity_status as step_verify_your_identity,

        onb.deposit_completed_at as step_deposit_completed_at,
        onb.sexual_harassment_training_completed_at as step_sexual_harassment_training_completed_at,
        onb.sign_contract_completed_at as step_sign_contract_completed_at,
        onb.signing_bonus_completed_at as step_signing_bonus_completed_at,
        onb.verify_your_identity_completed_at as step_verify_your_identity_completed_at,

        -- Adjustment Requests
        iff(eoradj.adjustments_needing_approval > 0, true, false) as has_adjs_to_approve,
        iff(eoradj.has_fixed_adjustment_from_quote_flow > 0, true, false) as has_fixed_adjustment_from_quote_flow,

        -- Termination End Date
        iff(ted.status = 'COMPLETED', c.termination_end_date::timestamp_ntz, null) as termination_completed_end_date,
        iff(
            ted.status in ('COMPLETED', 'AWAITING_REFUND'),
            c.termination_end_date::timestamp_ntz - interval '6 months' + interval '1 day' < c.start_date::timestamp_ntz,
            null
        )
            as is_tenure_shorter_than_6_months,

        -- Count Cancelled Terminations
        ct.count_cancelled_terminations,

        -- Final Payments
        iff(efp.eor_contract_id is null, false, true) as is_final_invoice_paid, --Note: This column has not been used. Consider deprecating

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

        -- Update Timestamps
        es.updated_at as sow_updated_at,
        emp.updated_at as employee_profile_updated_at,

        -- I9 Fields
        iff(c.start_date::date >= '2023-08-01'::date, true, false) as is_new_i9_process,
        case
            when ec.employment_country = 'US' and is_new_i9_process = 'no' and i9_2.status != 'approved' or i9_2.status is null
                then '2023-08-31'::date
            when ec.employment_country = 'US' and is_new_i9_process = 'yes' and i9_2.status != 'approved' or i9_2.status is null
                then dateadd('day', 3, c.start_date::date)
        end as i9_deadline,
        iff(ec.employment_country = 'US', datediff('hour', current_timestamp(), i9_deadline) / 24, null) as i9_days_left_before_deadline,
        iff(i9_2.status = 'approved', true, false) as is_i9_section_2_approved,

        -- Benefit Fields
        c.eor_signed_sow_at is not null
        and c.client_signed_at is not null
        and c.worker_signed_at is not null
        and c.eor_signed_ea_at is not null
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
        coalesce(not is_fully_countersigned and c.is_likely_fake_contract, false) as is_probable_fake_quote,

        -- Boolean: Is EOR Contract from a Draft Quote?
        dq.contract_id is not null as is_quote_from_draft,

        -- Identify Duplicate Contracts
        coalesce(dupes.is_duplicate, false) as is_duplicate,
        coalesce(dupes.is_or_has_duplicates, false) as is_or_has_duplicates,
        dupes.duplicate_original_eor_contract_id,

        -- Cost Calculator Usage
        ccu.first_offboarding_calculator_usage_at,
        ccu.first_used_offboarding_assistant_to_end_contract_at,
        -- Null if contract has no termination
        coalesce(ccu.first_offboarding_calculator_usage_at, '2100-01-01')
        < c.termination_created_at as is_offboarding_calculator_used_before_termination,
        coalesce(ccu.first_used_offboarding_assistant_to_end_contract_at, '2100-01-01')
        < c.termination_created_at as is_offboarding_assistant_used_to_request_termination,
        is_offboarding_calculator_used_before_termination or
        is_offboarding_assistant_used_to_request_termination as is_offboarding_tool_used_before_termination,

        -- Mobility Flags
        mob.has_mobility_revenue,
        mob.has_mobility_management_fee_revenue,

        -- Benefits offer and enrollment fields
        bf.is_healthcare_benefit_offered,
        bf.is_life_benefit_offered,
        bf.is_pension_benefit_offered,
        bf.is_meal_voucher_offered,
        bf.is_fertility_benefit_offered,
        bf.is_mental_health_benefit_offered,
        bf.is_enrolled_to_healthcare_benefit,
        bf.is_enrolled_to_life_benefit,
        bf.is_enrolled_to_pension_benefit,
        bf.is_enrolled_to_meal_voucher_benefit,
        bf.is_enrolled_to_fertility_benefit,
        bf.is_enrolled_to_mental_health_benefit,
        bf.is_healthcare_benefit_mandatory,
        bf.is_life_benefit_mandatory,
        bf.is_pension_benefit_mandatory,
        bf.is_meal_voucher_benefit_mandatory,
        bf.is_fertility_benefit_mandatory,
        bf.is_mental_health_benefit_mandatory

    from
        -- Primary Joins
        {{ ref('stg_deel_public__eor_contracts') }} as ec
        inner join {{ ref('int_contracts') }} as c
            on ec.contract_id = c.contract_id
        left join {{ ref('int_contracts') }} as empc
            on ec.employee_contract_id = empc.contract_id
        left join {{ ref('int_eors') }} as eors
            on ec.eor_id = eors.eor_id
        left join {{ ref('stg_deel_public_eor__eor_sow') }} as es
            on
                ec.eor_contract_id = es.eor_contract_id
                and es.status = 'active'
        left join {{ ref('stg_deel_public__organizations') }} as org
            on c.organization_id = org.organization_id
        left join {{ ref('stg_deel_public__profile') }} as emp
            on ec.employee_profile_id = emp.profile_id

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
            on c.compensation_currency = cfpa.to_currency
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
        left join termination_end_date as ted
            on ec.eor_contract_id = ted.eor_contract_id
        left join cancelled_terminations as ct
            on ec.eor_contract_id = ct.eor_contract_id
        left join {{ ref('int_contract_onboarding_steps') }} as onb
            on ec.eor_contract_id = onb.eor_contract_id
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
        left join cost_calculator_usage as ccu
            on c.contract_oid = ccu.contract_oid
        left join {{ ref('stg_deel_public__draft_quotes') }} as dq
            on ec.contract_id = dq.contract_id
        left join {{ ref('int_contract_milestone_dates') }} as mile
            on ec.contract_id = mile.contract_id
        left join {{ ref('int_eor_duplicate_contracts') }} as dupes
            on ec.eor_contract_id = dupes.eor_contract_id
        left join {{ ref('stg_deel_eor_experience__template_instances') }} as ti
            on ec.ea_template_instance_id = ti.template_instance_id
        left join mobility_flags as mob
            on ec.contract_id = mob.contract_id
        left join benefits_flags as bf
            on ec.contract_id = bf.contract_id

)

select *
from final
