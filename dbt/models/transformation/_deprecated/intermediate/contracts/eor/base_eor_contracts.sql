-- base_eor_contracts.sql

{{ config(
    materialized = 'table',
    schema = 'base',
    tags = ['hourly', 'eor'],
    enabled = False
) }}

with conversion_for_pricing_amount as (
    select
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
    where conversion_date::date = current_date - interval '1 day'
),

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
                and i.is_paid = true
                and i.type = 'EOR_DEPOSIT'
    group by 1
),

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

eor_revs as (
    select
        ec.eor_contract_id,
        case
            when ec.exclusivity_end > current_date() then 0 -- contract still fee now
            when eor.profile_id in (48207, 43588) then 0.25 -- DR-2450
            when eor.profile_id in (35933) then 0.2 -- DR-3675
            when eor.profile_id in (47046) then 0.2 -- DR-3675
            when eor.profile_id in (35470) then 0.1 -- DR-3675
            when eor.is_affiliate = true then 1
            when eor.is_deel = true then 1
            when eor.original_eor_management_commission is not null then eor.original_eor_management_commission
            when eor.country in (
                'AM', 'AL', 'ZA', 'BR', 'NZ', 'HR', 'PL', 'DK', 'NO', 'LT', 'IN', 'TR', 'KE', 'NG', 'RO', 'RU', 'LV', 'MY', 'RS',
                'TN', 'UA', 'BY', 'AT', 'PA', 'UY', 'FI', 'CZ', 'CY', 'AQ', 'BG', 'SK', 'MA', 'BA', 'RW', 'KR', 'CR', 'CL', 'LK',
                'VN', 'HU'
            ) then 1
            when eor.country in ('ID', 'CN', 'PR') then 0.3
            when eor.country in ('CH') then 0.18
            when eor.country = 'AE' and ec.exclusivity_end is not null then 0.3
            when eor.country = 'AE' and eor.is_deel = false then 0.2
            when eor.country = 'AE' then 1
            when eor.country = 'US' and ec.exclusivity_end is not null then 1
            when eor.country = 'US' then 0
            when eor.country = 'CA' and ec.exclusivity_end is not null then 1
            when eor.country = 'CA' then 0
            when eor.country = 'DE' and ec.exclusivity_end is not null then 1
            when eor.country = 'DE' then 0
            when eor.country = 'GB' and ec.exclusivity_end is not null then 1
            when eor.country = 'GB' then 0
            when eor.country = 'IL' and ec.exclusivity_end is not null then 1
            when eor.country = 'IL' then 0
            else 0
        end as eor_management_commission,
        eor.pay_day
    from
        {{ ref('stg_deel_public__eor_contracts') }} as ec
        left join {{ ref('stg_deel_public_eor__eors') }} as eor
            on ec.eor_id = eor.eor_id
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
    from {{ source('deel_public', 'eor_final_payments') }} as efp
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
    where is_published = true --enforces uniqueness
    qualify row_number() over (partition by country_code order by updated_at desc) = 1 -- workaround for a bug where there can be two active country_codes
),

msa_details as (
    select
        cad.eor_contract_id,
        ad.addon_id,
        ad.template_name as msa_template_name,
        ad.attachment is not null as msa_has_attachment,
        ad.effective_date as msa_effective_date,
        ad.deel_signed_at as msa_deel_signed_at,
        ad.client_signed_at as msa_client_signed_at,
        ad.template_name in ('deel_shield_msa', 'deel_msa_v202208') as is_offboarding_fee_required
    from {{ ref('stg_deel_public_eor__eor_contract_addons') }} as cad
        left join {{ ref('stg_deel_public_eor__eor_addons') }} as ad
            on cad.addon_id = ad.addon_id
    where
        ad.addon_type = 'MSA'
        and ad.deleted_at is null
    qualify
        row_number() over (partition by cad.eor_contract_id order by ad.effective_date desc) = 1
),

expected_pay_date as (
    select
        e.id,
        min(eve.end) as eor_expected_pay_date
    from {{ source('deel_public', 'eors') }} as e
        left join {{ source('deel_employment', 'payroll_settings') }} as ps
            on
                e.legalentityid = ps.payroll_legal_entity_id
                and e.icpid = ps.icp_id
        left join {{ source('deel_employment', 'payroll_events') }} as eve
            on
                ps.id = eve.payroll_settings_id
                and eve.state in ('OPEN', 'LOCKED')
                and eve.end > current_date()
                and eve.type = 'REGULAR'
    group by 1
),

termination_end_date as (
    select
        eor_contract_id,
        end_date,
        status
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

final as (
    select
        ec.eor_contract_id,
        es.eor_sow_id as active_eor_sow_id,
        ec.contract_id,
        ec.employee_contract_id,
        ec.employee_profile_id,
        ec.health_plan_id,
        ec.eor_id,
        ec.refund_client_method_id,
        ec.created_at as created_at,
        ec.updated_at as eor_contract_updated_at,
        coalesce(ec.quote_requested_at, ec.created_at) as quote_requested_at,
        ec.quote_rejection_reason,
        quote_rejection_logs.rejection_type as first_rejection_type,
        quote_rejection_logs.rejection_reason as first_rejection_reason,
        quote_rejection_logs.rejection_message as first_rejection_message,
        quote_rejection_logs.created_at as first_rejection_at,
        ec.quote_responded_at,
        convert_timezone(
            case c.timezone -- Move case to fact_contract and read from it
                when 'Europe/Saratov' then 'Etc/GMT-4'
                when 'Africa/Casablanca' then 'Etc/GMT-1'
                when 'Europe/Saratov' then 'Etc/GMT-4'
                when 'Asia/Atyrau' then 'Etc/GMT-5'
                when 'Asia/Qostanay' then 'Etc/GMT-6'
                when 'Asia/Yangon' then 'Asia/Rangoon'
                when 'Asia/Famagusta' then 'Asia/Nicosia'
                when 'America/Nuuk' then 'America/Godthab'
                when 'America/Punta_Arenas' then 'America/Santiago'
                else coalesce(c.timezone, 'UTC')
            end,
            coalesce(es.start_date, ec.start_date)
        ) as start_date_tz,  -- ec.start_date subset of es.start_date
        convert_timezone(
            case c.timezone -- Move case to fact_contract and read from it
                when 'Europe/Saratov' then 'Etc/GMT-4'
                when 'Africa/Casablanca' then 'Etc/GMT-1'
                when 'Europe/Saratov' then 'Etc/GMT-4'
                when 'Asia/Atyrau' then 'Etc/GMT-5'
                when 'Asia/Qostanay' then 'Etc/GMT-6'
                when 'Asia/Yangon' then 'Asia/Rangoon'
                when 'Asia/Famagusta' then 'Asia/Nicosia'
                when 'America/Nuuk' then 'America/Godthab'
                when 'America/Punta_Arenas' then 'America/Santiago'
                else coalesce(c.timezone, 'UTC')
            end,
            es.late_start_date
        ) as late_start_date_tz,
        coalesce(late_start_date_tz, start_date_tz) as actual_start_date,
        es.end_date,
        epd.eor_expected_pay_date,
        es.end_date is not null as is_definite_contract,
        coalesce(c.completion_date, ted.end_date, es.end_date) as benefit_reporting_end_date,
        ec.exclusivity_end,
        ec.employment_country,
        ecc.supports_automatic_quote_generation,
        ec.country_data_version_id,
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
        end as employment_state,
        es.effective_date as sow_effective_date,
        es.status as sow_status,
        es.scope,
        trim(es.job_title) as job_title,
        es.employee_legal_name,
        es.employee_email,
        es.employee_address,
        es.employee_nationality,
        es.employee_personal_id,
        es.employment_type,
        es.employee_qualification,
        es.time_off_type,
        es.sent_to_client_at,
        es.sent_to_employee_at,
        c.currency as currency,
        c.timezone,
        ec.first_month_employer_cost,
        ec.first_month_salary,
        es.employer_cost,
        es.salary,
        round(iff(c.currency ilike 'USD%', es.salary, es.salary / cfpa.fx_rate)) as salary_usd,
        ec.signing_bonus,
        round(iff(c.currency ilike 'USD%', ec.signing_bonus, ec.signing_bonus / cfpa.fx_rate)) as signing_bonus_usd,
        ec.deposit_months,
        ec.health_allowance,
        ec.health_insurance_plan_status,
        ec.health_insurance_amount_paid,
        ec.number_of_dependents_on_plan,
        ec.health_insurance_update_at,
        ec.employee_selected_health_plan_id,
        ec.health_insurance_registration_number,
        ec.health_settings,
        ec.health_settings['healthCoverAll']::boolean as health_setting_cover_all,
        ec.health_settings['healthCoverDependents']::boolean as health_setting_cover_dependents,
        ec.health_insurance_offer_status,
        ec.health_allowance_realized,
        ec.health_insurance_amount_realized,
        ec.health_insurance_last_ingest_at,
        ec.has_work_visa,
        coalesce(sub.contract_oid is not null, false) as has_mobility_management_fee_subscription,
        ec.quote,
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
        round(
            coalesce(
                es.eor_management_fee_usd, es.management_fee_usd, iff(c.currency ilike 'USD%', es.management_fee, es.management_fee / cfpa.fx_rate)
            )
        ) as management_fee_usd,
        coalesce(es.eor_management_fee, es.management_fee) as management_fee,
        es.health_benefit,
        es.variable,
        es.annual_variable_compensation,
        es.organization_type,
        es.holidays_type,
        es.probation_period_type,
        es.probation_period,
        ec.is_ea_review_enabled,
        ec.ea_client_reviewed_at,
        ec.ea_request_changes_reason,
        ec.is_fx_contract,
        ec.is_auto_quote_validation_passed,
        ec.ending_type,
        ec.ending_additional_info,
        ec.ending_approval_status,
        ec.ending_approved_at,
        ec.end_date_confirmed_at,
        ec.ending_documents_confirmed_at,
        ec.ending_final_payment_confirmed_at,
        ec.registered_by_icp,
        ec.registered_by_icp_at,
        ec.was_migrated_to_gp,
        ec.payroll_eligible as is_payroll_eligible,
        ec.cancellation_reason,
        ec.cancellation_message,
        ec.is_employee_onboarding_delayed,
        ec.is_early_invoice_enabled,
        iff(efp.eor_contract_id is null, false, true) as is_final_invoice_paid,
        --Contract Signature Timestamps
        c.contractor_signed_at as deel_sign_sow_at,
        c.client_signed_at as client_sign_sow_at,
        empc.contractor_signed_at as employee_sign_ea_at,
        empc.client_signed_at as deel_countersign_ea_at,
        -- Custom fields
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
        -- Deposit fields
        ed.first_deposit_created_at,
        ed.first_deposit_due_at,
        ed.first_deposit_paid_at,
        ed.count_deposits,
        ed.total_deposit_paid,
        ed.total_deposit_paid_usd,
        -- Rev fields
        erev.eor_management_commission,
        erev.pay_day,
        -- Severance accruals fields
        sa.amount_paid as severance_accrual_amount_paid,
        sa.total_amount as severance_accrual_total_amount,
        sa.status as severance_accrual_status,
        sa.paid_months as severance_accrual_paid_months,
        sa.total_months as severance_accrual_total_months,
        msa.msa_template_name,
        msa.msa_has_attachment,
        msa.msa_effective_date,
        msa.msa_deel_signed_at,
        msa.msa_client_signed_at,
        msa.is_offboarding_fee_required,
        -- Termination end date
        iff(ted.status = 'COMPLETED', ted.end_date::timestamp_ntz, null) as termination_end_date,
        iff(ted.status = 'COMPLETED', ted.end_date::timestamp_ntz - interval '6 months' + interval '1 day' < actual_start_date::timestamp_ntz, null)
            as is_tenure_shorter_than_6_months

    from
        {{ ref('stg_deel_public__eor_contracts') }} as ec
        left join {{ ref('stg_deel_public_eor__eor_sow') }} as es
            on
                ec.eor_contract_id = es.eor_contract_id
                and es.status = 'active'
        left join {{ ref('stg_deel_public__contract') }} as c
            on ec.contract_id = c.contract_id
        left join {{ ref('stg_deel_public__contract') }} as empc
            on ec.employee_contract_id = empc.contract_id
        left join {{ ref("stg_deel_mobility__subscriptions") }} as sub
            on c.contract_oid = sub.contract_oid
        left join {{ ref('stg_deel_public__profile') }} as con
            on c.contractor_profile_id = con.profile_id
        left join {{ ref('stg_deel_public__profile') }} as emp
            on ec.employee_profile_id = emp.profile_id
        -- Other joins
        left join conversion_for_pricing_amount as cfpa
            on c.currency = cfpa.to_currency
        left join grouped_deposits as ed
            on ec.eor_contract_id = ed.eor_contract_id
        left join eor_revs as erev
            on ec.eor_contract_id = erev.eor_contract_id
        left join proof_of_work_details as pow
            on ec.employee_profile_id = pow.profile_id and ec.employment_country = pow.country
        left join proof_of_work_details_mobility as powm
            on ec.contract_id = powm.contract_id
        left join eor_final_payments as efp
            on ec.eor_contract_id = efp.eor_contract_id
        left join severance_accruals as sa
            on ec.eor_contract_id = sa.eor_contract_id
        left join employee_cost_country as ecc
            on ec.employment_country = ecc.country_code
        left join msa_details as msa
            on ec.eor_contract_id = msa.eor_contract_id
        left join expected_pay_date as epd
            on ec.eor_id = epd.id
        left join termination_end_date as ted
            on ec.eor_contract_id = ted.eor_contract_id
        left join quote_rejection_logs
            on ec.eor_contract_id = quote_rejection_logs.eor_contract_id
        where {{ filter_out_test_data(contract_id_field = 'ec.contract_id') }}
        and {{ filter_out_test_data(contract_id_field = 'ec.employee_contract_id') }}
)

select
    eor_contract_id,
    active_eor_sow_id,
    contract_id,
    employee_contract_id,
    employee_profile_id,
    health_plan_id,
    eor_id,
    refund_client_method_id,
    created_at,
    eor_contract_updated_at,
    quote_requested_at,
    quote_rejection_reason,
    first_rejection_type,
    first_rejection_reason,
    first_rejection_message,
    first_rejection_at,
    quote_responded_at,
    start_date_tz as start_date,
    late_start_date_tz as late_start_date,
    actual_start_date,
    end_date,
    benefit_reporting_end_date,
    eor_expected_pay_date,
    is_definite_contract,
    exclusivity_end,
    employment_country,
    supports_automatic_quote_generation,
    country_data_version_id,
    employment_state,
    sow_effective_date,
    sow_status,
    scope,
    job_title,
    employee_legal_name,
    employee_email,
    employee_address,
    employee_nationality,
    employee_personal_id,
    employment_type,
    employee_qualification,
    time_off_type,
    sent_to_client_at,
    sent_to_employee_at,
    currency,
    timezone,
    first_month_employer_cost,
    first_month_salary,
    employer_cost,
    salary,
    salary_usd,
    signing_bonus,
    signing_bonus_usd,
    deposit_months,
    health_allowance,
    health_insurance_plan_status,
    health_insurance_amount_paid,
    number_of_dependents_on_plan,
    health_insurance_update_at,
    employee_selected_health_plan_id,
    health_insurance_registration_number,
    health_settings,
    health_setting_cover_all,
    health_setting_cover_dependents,
    health_insurance_offer_status,
    health_allowance_realized,
    health_insurance_amount_realized,
    health_insurance_last_ingest_at,
    has_work_visa,
    has_mobility_management_fee_subscription,
    quote,
    proof_of_work_status,
    proof_of_work_expiration_date,
    management_fee_usd,
    management_fee,
    health_benefit,
    variable,
    annual_variable_compensation,
    organization_type,
    holidays_type,
    probation_period_type,
    probation_period,
    is_ea_review_enabled,
    ea_client_reviewed_at,
    ea_request_changes_reason,
    is_fx_contract,
    is_auto_quote_validation_passed,
    ending_type,
    ending_additional_info,
    ending_approval_status,
    ending_approved_at,
    end_date_confirmed_at,
    ending_documents_confirmed_at,
    ending_final_payment_confirmed_at,
    registered_by_icp,
    registered_by_icp_at,
    was_migrated_to_gp,
    is_payroll_eligible,
    cancellation_reason,
    cancellation_message,
    is_employee_onboarding_delayed,
    is_early_invoice_enabled,
    is_final_invoice_paid,
    --Contract Signature Timestamps
    deel_sign_sow_at,
    client_sign_sow_at,
    employee_sign_ea_at,
    deel_countersign_ea_at,
    -- Custom fields
    is_fully_countersigned,
    created_date_category,
    -- Deposit fields
    first_deposit_created_at,
    first_deposit_due_at,
    first_deposit_paid_at,
    count_deposits,
    total_deposit_paid,
    total_deposit_paid_usd,
    -- Rev fields
    eor_management_commission,
    pay_day,
    -- Severance accruals fields
    severance_accrual_amount_paid,
    severance_accrual_total_amount,
    severance_accrual_status,
    severance_accrual_paid_months,
    severance_accrual_total_months,
    msa_template_name,
    msa_has_attachment,
    msa_effective_date,
    msa_deel_signed_at,
    msa_client_signed_at,
    is_offboarding_fee_required,
    -- Termination end date
    termination_end_date,
    is_tenure_shorter_than_6_months

from final
