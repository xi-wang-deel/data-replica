{{ config(
    materialized = "table",
    schema = "base",
    tags = ["hourly", "eor"]
) }}

-- ToDo: Break up into multiple tables again
-- ToDo: Multiple healthcare providers per EOR
with pivoted_onboarding_steps as (
    select
        eor_contract_id,
        max(case when name = 'additional_details' then status end) as step_additional_details,
        max(case when name = 'bank_details' then status end) as step_bank_details,
        max(case when name = 'compliance_docs' then status end) as step_compliance_docs,
        max(case when name = 'deposit' then status end) as step_deposit,
        max(case when name = 'sexual_harassment_training' then status end) as step_sexual_harassment_training,
        max(case when name = 'sign_contract' then status end) as step_sign_contract,
        max(case when name = 'sign_up' then status end) as step_sign_up,
        max(case when name = 'signing_bonus' then status end) as step_signing_bonus
    from {{ active_snapshot('employee_onboarding_steps_snapshot') }}
    group by 1
),

grouped_deposits as (
    select
        ed.eor_contract_id,
        min(ed.created_at) as first_deposit_created_at,
        min(ed.due_date) as first_deposit_due_at,
        min(i.paid_at) as first_deposit_paid_at,
        max(ed.updated_at) as updated_at,
        count(*) as count_deposits,
        round(sum(i.amount),2) as total_deposit_paid,
        round(sum(i.amount_usd),2) as total_deposit_paid_usd
    from 
        {{ active_snapshot('eor_deposits_snapshot') }} ed
        left join {{ ref('base_invoices') }} i
            on i.invoice_id = ed.invoice_id
            and i.status = 'paid'
    group by 1
),

has_uptodate_bank_info as (
    select
        employee_profile_id,
        updated_at as bank_info_updated_at,
        payload as bank_info_payload
    from {{ active_snapshot('employee_bank_info_snapshot') }}
    where status = 'approved'
),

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
        --row_number() over (partition by eor_contract_id order by dbt_valid_from) != 1 and
        ifnull(lag(health_plan_id) over (partition by eor_contract_id order by dbt_valid_from), 0) != ifnull(health_plan_id, 0)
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
        health_insurance_amount_realized,
        lag(employee_selected_health_plan_id) over (partition by eor_contract_id order by dbt_valid_from) as previous_health_plan_id
    from
        {{ ref('eor_contract_snapshot') }}
    qualify
        ifnull(lag(health_insurance_amount_realized) over (partition by eor_contract_id order by dbt_valid_from), 0) != ifnull(health_insurance_amount_realized, 0)
        or ifnull(lag(employee_selected_health_plan_id) over (partition by eor_contract_id order by dbt_valid_from), employee_selected_health_plan_id) != employee_selected_health_plan_id
),

last_employee_selected_health_plan_update as (
    select
        eor_contract_id,
        min(dbt_valid_from) as health_plan_enrolled_at,
        max(dbt_valid_from) as health_plan_updated_at
    from employee_selected_health_plan_changes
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
        and (ifnull(lag(employment_country) over (partition by eor_contract_id order by dbt_valid_from), '0') != ifnull(employment_country, '0')
            or ifnull(lag(employment_state) over (partition by eor_contract_id order by dbt_valid_from), '0') != ifnull(employment_state, '0')
            or ifnull(lag(health_allowance) over (partition by eor_contract_id order by dbt_valid_from), '0') != ifnull(health_allowance, '0')
            or ifnull(lag(health_settings['healthCoverAll']::text) over (partition by eor_contract_id order by dbt_valid_from), '') != ifnull(health_settings['healthCoverAll']::text, '')
            or ifnull(lag(health_settings['healthCoverDependents']::text) over (partition by eor_contract_id order by dbt_valid_from), '') != ifnull(health_settings['healthCoverDependents']::text, '')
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
        and (ifnull(lag(start_date) over (partition by eor_contract_id order by dbt_valid_from), '2000-01-01') != ifnull(start_date, '2000-01-01')
            or ifnull(lag(end_date) over (partition by eor_contract_id order by dbt_valid_from), '2000-01-01') != ifnull(end_date, '2000-01-01')
            or ifnull(lag(late_start_date) over (partition by eor_contract_id order by dbt_valid_from), '2000-01-01') != ifnull(late_start_date, '2000-01-01')
            or ifnull(lag(employee_legal_name) over (partition by eor_contract_id order by dbt_valid_from), '') != ifnull(employee_legal_name, '')
            or ifnull(lag(employee_email) over (partition by eor_contract_id order by dbt_valid_from), '') != ifnull(employee_email, '')
            or ifnull(lag(salary) over (partition by eor_contract_id order by dbt_valid_from), 0) != ifnull(salary, 0)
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
        ifnull(lag(salary) over (partition by eor_contract_id order by dbt_valid_from), 0) != ifnull(salary, 0)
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
        and (ifnull(lag(effective_date) over (partition by contract_id order by dbt_valid_from), '2000-01-01') != ifnull(effective_date, '2000-01-01')
            or ifnull(lag(completed_at) over (partition by contract_id order by dbt_valid_from), '2000-01-01') != ifnull(completed_at, '2000-01-01')
            or ifnull(lag(currency) over (partition by contract_id order by dbt_valid_from), '') != ifnull(currency, '')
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
        profile_id,
        dbt_valid_from,
        dbt_valid_to
    from
        {{ ref('profile_snapshot') }}
    where profile_type = 'contractor'
    qualify 
        row_number() over (partition by profile_id order by dbt_valid_from) != 1
        and (ifnull(lag(company_data['personal']['firstName']::varchar) over (partition by profile_id order by dbt_valid_from), '') != ifnull(company_data['personal']['firstName']::varchar, '')
            or ifnull(lag(company_data['personal']['lastName']::varchar) over (partition by profile_id order by dbt_valid_from), '') != ifnull(company_data['personal']['lastName']::varchar, '')
            or ifnull(lag(company_data['personal']['birthDate']::varchar) over (partition by profile_id order by dbt_valid_from), '') != ifnull(company_data['personal']['birthDate']::varchar, '')
            or ifnull(lag(company_data['personal']['country']::varchar) over (partition by profile_id order by dbt_valid_from), '') != ifnull(company_data['personal']['country']::varchar, '')
            or ifnull(lag(company_data['personal']['city']::varchar) over (partition by profile_id order by dbt_valid_from), '') != ifnull(company_data['personal']['city']::varchar, '')
            or ifnull(lag(company_data['personal']['street']::varchar) over (partition by profile_id order by dbt_valid_from), '') != ifnull(company_data['personal']['street']::varchar, '')
            or ifnull(lag(company_data['personal']['zip']::varchar) over (partition by profile_id order by dbt_valid_from), '') != ifnull(company_data['personal']['zip']::varchar, '')
            or lag(coalesce(company_data['personal']['province']::varchar, 
                company_data['province']::varchar,
                company_data['state']::varchar,
                company_data['personal']['state']::varchar,
                '')) over (partition by profile_id order by dbt_valid_from) != 
                coalesce(company_data['personal']['province']::varchar, 
                    company_data['province']::varchar, 
                    company_data['state']::varchar, 
                    company_data['personal']['state']::varchar, 
                    '')
        )
),

last_contractor_changes as (
    select
        profile_id,
        max(dbt_valid_from) as contractor_updated_at
    from contractor_changes
    group by 1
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
        coalesce(ctf.filename, conf.filename) as filename
    from 
        {{ active_snapshot('eor_contract_snapshot') }} ec
        left join {{ active_snapshot('contract_snapshot') }} c
            on c.contract_id = ec.contract_id 
            and c.contract_type = 'eor'
        join {{ active_snapshot('contract_requirements_snapshot') }} cr
            on cr.country = c.country
            and (cr.state = c.state or cr.state is null or c.state is null)
            and cr.type = 'employee'
        left join {{ active_snapshot('contract_files_snapshot') }} ctf
            on ctf.contract_id = c.contract_id
            and ctf.contract_requirement_id = cr.contract_requirement_id
        left join {{ active_snapshot('contractor_files_snapshot') }} conf
            on conf.profile_id = ec.employee_profile_id
),

contract_requirements_summary as (
    select
        eor_contract_id,
        contract_id,
        count(distinct requirement_id) as total_requirements,
        count(distinct case when (is_optional != 'true' or is_optional is null) then requirement_id end) as total_non_optional_requirements,
        count(distinct case when filename is not null then requirement_id end) as total_uploaded_files,
        count(distinct case when (is_optional != 'true' or is_optional is null) and filename is not null then requirement_id end) as total_non_optional_uploaded_files,
        count(distinct requirement_id) - count(distinct case when filename is not null then requirement_id end) as total_missing_files,
        count(distinct case when(is_optional != 'true' or is_optional is null) then requirement_id end) - count(distinct case when (is_optional != 'true' or is_optional is null) and filename is not null then requirement_id end) as total_non_optional_missing_files
    from temp_contract_requirements
    group by 1,2
),

conversion_for_pricing_amount as (
    select
        fxt.from_currency,
        fxt.to_currency,
        avg(fxt.rate) as rate
    from {{ ref('forex') }} fxt
    where fxt.conversion_date::date = current_date - interval '1 day'
    group by 1, 2
)

select
    ec.eor_contract_id, 
    ec.contract_id, 
    ec.employee_contract_id, 
    ec.employee_profile_id, 
    ec.health_plan_id,
    eor.eor_id,
    eor.profile_id as eor_profile_id,
    eor.team_id as eor_team_id,
    eor.eor_taxdata_id,
    ec.refund_client_method_id,
    {{ dbt_greatest(['ec.updated_at', 'es.updated_at', 'ed.updated_at', 'eda.updated_at']) }} as updated_at,
    {{ dbt_greatest(['lecc.eor_contract_updated_at', 'lesc.eor_sow_updated_at', 'lcc.contract_updated_at', 'lconc.contractor_updated_at', 'es.created_at', 'es.eor_client_signed_at', 'es.eor_employee_signed_at', 'es.client_signed_at', 'es.employee_signed_at']) }} as start_end_date_updated_at,
    ec.created_at as created_at, 
    ec.updated_at as eor_contract_updated_at,
    ifnull(ec.quote_requested_at, ec.created_at) as quote_requested_at,
    ec.quote_responded_at,
    case
        when ec.data['terminationInProgress']::boolean = true then 1
        else 0
    end as is_termination_in_progress,
    es.created_at as sow_created_at,
    es.sent_to_client_at,
    es.sent_to_employee_at,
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
            else ifnull(c.timezone, 'UTC')
        end,
        ifnull(es.start_date, ec.start_date)
    ) as start_date,  -- ec.start_date subset of es.start_date
    es.effective_date,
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
            else ifnull(c.timezone, 'UTC')
        end,
        es.late_start_date
    ) as late_start_date,
    es.end_date,
    ec.exclusivity_end,
    ec.employment_country, 
    case
        when ec.employment_country in ('US', 'CA') then coalesce(ec.employment_state, emp.company_data['personal']['province']::varchar, emp.company_data['province']::varchar, emp.company_data['state']::varchar, emp.company_data['personal']['state']::varchar)
        else ec.employment_state
    end as employment_state,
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
    hubi.bank_info_updated_at,
    hubi.bank_info_payload,
    c.currency as currency,
    ec.first_month_employer_cost, 
    ec.first_month_salary, 
    es.employer_cost,
    es.salary,
    round(iff(c.currency ilike 'USD%', es.salary, es.salary / cfpa.rate)) as salary_usd,
    ec.signing_bonus,
    round(iff(c.currency ilike 'USD%', ec.signing_bonus, ec.signing_bonus / cfpa.rate)) as signing_bonus_usd,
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
    ec.has_work_visa, 
    ec.quote,
    ec.proof_of_work_status,
    ec.proof_of_work_expiration_date,
    round(coalesce(es.management_fee_usd, iff(c.currency ilike 'USD%', es.management_fee, es.management_fee / cfpa.rate))) as management_fee_usd,
    eor.quote_currency as quote_currency,
    es.management_fee,
    es.health_benefit,
    es.variable,
    es.organization_type,
    es.holidays_type,
    es.probation_period_type,
    eor.country as eor_country,
    case
        when eor.is_affiliate = 'true' then 'affiliate'
        when eor.is_deel = 'true' then 'deel'
        else 'partner'
    end as eor_type,
    con.email as eor_email,
    iff(con.name = 'Deel', con.name || ' ' || con.country, con.name) as eor_name,
    case
        when eor.is_affiliate = true then 1
        when eor.is_deel = true then 1
        when eor.management_commission is not null then eor.management_commission
        when eor.country in ('AM', 'AL', 'ZA', 'BR', 'NZ', 'HR', 'PL', 'DK', 'NO', 'LT', 'IN', 'TR', 'KE', 'NG', 'RO', 'RU', 'LV', 'MY', 'RS',
                             'TN', 'UA', 'BY', 'AT', 'PA', 'UY', 'FI', 'CZ', 'CY', 'AQ', 'BG', 'SK', 'MA', 'BA', 'RW', 'KR', 'CR', 'CL', 'LK',
                             'VN', 'HU') then 1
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
    eor.management_commission as original_eor_management_commission,
    cli.email as client_email,
    cli.name as client_name,
    cli.country as client_country,
    eor.payment_due_day as eor_payment_due_day,
    eor.is_affiliate as eor_is_affiliate,
    eor.is_deel as eor_is_deel,
    eor.is_deposit_accrual_enabled as eor_is_deposit_accrual_enabled,
    eor.is_enabled as eor_is_enabled,
    eor.is_internal as eor_is_internal,
    eor.has_health_insurance as eor_has_health_insurance,
    eor.has_work_visa as eor_has_work_visa,
    eor.first_payroll_lock,
    eor.second_payroll_lock,
    eor.first_payroll_end,
    eor.payroll_cycle_type,
    eor.is_invoice_breakdown_enabled,
    eor.pay_day_type,
    eor.pay_day,
    crs.total_requirements,
    crs.total_non_optional_requirements,
    crs.total_uploaded_files,
    crs.total_non_optional_uploaded_files,
    crs.total_missing_files,
    crs.total_non_optional_missing_files,
    ed.first_deposit_created_at,
    ed.first_deposit_due_at,
    ed.first_deposit_paid_at,
    ed.count_deposits,
    ed.total_deposit_paid,
    ed.total_deposit_paid_usd,
    eda.created_at as deposit_accrual_created_at,  -- accruals are however only tracked as deposits when complete, need to derive from hourly_report
    eda.total_months as accrual_total_months,
    eda.months_left as accrual_months_left,
    eda.status as accrual_status,
    pos.step_additional_details,
    pos.step_bank_details,
    pos.step_compliance_docs,
    pos.step_deposit,
    pos.step_sexual_harassment_training,
    pos.step_sign_contract,
    pos.step_sign_up,
    pos.step_signing_bonus,
    ec.ending_type,
    ec.ending_additional_info,
    ec.ending_approval_status,
    ec.ending_approved_at,
    ec.end_date_confirmed_at,
    ec.ending_documents_confirmed_at,
    ec.ending_final_payment_confirmed_at,
    date_trunc(seconds,ec.ending_additional_info['requestedAt']::timestamp) as termination_requested_at,
    date_trunc(seconds,ec.ending_additional_info['requestedTerminationDate']::timestamp) as requested_termination_date,
    lhpu.health_plan_updated_at,
    lhpu.health_plan_enrolled_at,
    leshpu.health_plan_enrolled_at as employee_health_plan_enrolled_at,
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
            else ifnull(c.timezone, 'UTC')
        end,
        cesd.salary_effective_at
    ) as salary_effective_at
from 
    {{ active_snapshot('eor_contract_snapshot') }} ec
    left join {{ active_snapshot('eor_sow_snapshot') }} es
        on es.eor_contract_id = ec.eor_contract_id
        and es.status = 'active'
    left join {{ active_snapshot('contract_snapshot') }} c
        on c.contract_id = ec.contract_id 
        and c.contract_type = 'eor'
    left join {{ active_snapshot('profile_snapshot') }} con
        on con.profile_id = c.contractor_profile_id
    left join {{ active_snapshot('profile_snapshot') }} cli
        on cli.profile_id = c.client_profile_id
    left join {{ active_snapshot('profile_snapshot') }} emp
        on emp.profile_id = ec.employee_profile_id
    left join {{ active_snapshot('eor_snapshot') }} eor
        on eor.eor_id = ec.eor_id
    left join grouped_deposits ed
        on ed.eor_contract_id = ec.eor_contract_id
    left join {{ active_snapshot('eor_deposit_accruals_snapshot') }} eda
        on eda.eor_contract_id = ec.eor_contract_id
    left join pivoted_onboarding_steps pos
        on pos.eor_contract_id = ec.eor_contract_id
    left join has_uptodate_bank_info as hubi
        on hubi.employee_profile_id = ec.employee_profile_id
    left join contract_requirements_summary crs
        on crs.eor_contract_id = ec.eor_contract_id
    left join last_health_plan_update lhpu
        on lhpu.eor_contract_id = ec.eor_contract_id
    left join last_eor_contract_changes lecc
        on lecc.eor_contract_id = ec.eor_contract_id
    left join last_eor_sow_changes lesc
        on lesc.eor_contract_id = ec.eor_contract_id
    left join current_eor_salary_date cesd
        on cesd.eor_contract_id = ec.eor_contract_id
    left join last_contract_changes lcc
        on lcc.contract_id = ec.contract_id
    left join last_contractor_changes lconc
        on lconc.profile_id = ec.employee_profile_id
    left join conversion_for_pricing_amount cfpa
        on cfpa.to_currency = c.currency
    left join last_employee_selected_health_plan_update leshpu
        on leshpu.eor_contract_id = ec.eor_contract_id
