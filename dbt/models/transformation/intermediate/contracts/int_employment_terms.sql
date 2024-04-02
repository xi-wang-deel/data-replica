-- int_employment_terms.sql

{{
 config(
   materialized = 'table',
   unique_key = 'employment_id',
   schema = 'contracts',
   tags = ['hourly']
 )
}}

with employment_term as (
    select *
    from {{ ref('stg_deel_employment__employment_terms') }}
    --some employment_id for GPs contracts have more than one status = ACTIVE. Should select the most recent one
    qualify row_number() over (partition by employment_id order by created_at desc) = 1
),

/*
    CTE to get the most recent gp contract dimensions
 */
gp_compensation as (
    select
        dc.contract_id,
        max(dc.effective_date) as effective_date,
        max(case when dci.name = 'scale' then dci.value end) as scale,
        max(case when dci.name = 'rate' then dci.value end) as rate,
        max(case when dci.name = 'payCurrency' then dci.value end) as pay_currency
    from {{ ref('stg_deel_public__gp_contract_data_changes') }} as dc
        left join {{ ref('stg_deel_public__gp_contract_data_change_items') }} as dci
            on dc.gp_contract_data_changes_id = dci.gp_contract_data_changes_id
    where dc.scope = 'SALARY'
    group by 1
),

/*
    CTE to get contract ID for EORs and work hours per week
     for salary calculation
 */
eor_work_hours as (
    select
        sow.eor_contract_id,
        c.contract_id,
        sow.work_hours_per_week
    from {{ ref('int_eor_sow') }} as sow
        left join {{ ref('stg_deel_public__eor_contracts') }} as c
            on sow.eor_contract_id = c.eor_contract_id
    qualify row_number() over (partition by sow.eor_contract_id order by sow.updated_at desc) = 1 --same eor contract could have one active and 1+ inactive sow
),

/*
    CTE to define the pay currency for PEO contracts
     For now PEO is only in US
 */
peo_contracts as (
    select
        deel_contract_id,
        iff(country = 'US', 'USD', null) as pay_currency
    from {{ ref('int_peo_contracts') }}
),

/*
    CTE for future work related to HRIS and IC contracts
 */
-- hris_sow as (
--     select
--     from {{ ref('stg_deel_public__contract') }}
-- ),

-- ic_contracts as (
--     select
--         contract_id,
--         contract_oid,
--         client_legal_entity_id,
--         job_title_name,
--         currency,
--         country,
--         effective_date,
--         initial_effective_date
--     from  {{ ref('stg_deel_public__contract') }}
--     where contract_type_main = 'ic'
-- ),

/*
    CTE with information for EOR, PEO and GP contracts
 */
contract_terms as (
    select
        et.employment_id,
        et.employment_terms_id,
        e.employee_id,
        coalesce(eorwh.contract_id, e.gp_contract_id) as contract_id,
        e.contract_oid,
        e.payroll_legal_entity_id as legal_entity_id,
        e.employment_status,
        et.job_title,
        et.scope,
        e.pto_yearly_allowance,
        et.status as employment_term_status,
        et.start_date as worker_start_date,
        et.end_date as worker_end_date,
        e.deel_payroll_start_date as worker_deel_payroll_start_date,
        e.onboarding_due_date,
        e.employment_country,
        e.employment_state,
        coalesce(gpc.effective_date, et.effective_date) as worker_compensation_effective_date,

        -- GROSS SALARY (rate)
        case
            when e.eor_contract_id is not null --EOR contract
                then
                    case
                        when et.scale = 'YEAR' then round(et.rate, 2)
                        --EOR contracts with the HOUR scale record the rate in annual value
                        when et.scale = 'HOUR' then round(et.rate / (52.143 * eorwh.work_hours_per_week), 2) -- 1year = 52.143 weeks
                    end
            when e.gp_contract_id is not null and peo.deel_contract_id is null --GP contracts
                then
                    case
                        when et.scale = 'YEAR' then round(et.rate, 2)
                        when et.scale = 'MONTH' then round(et.rate, 2)
                        when et.scale = 'TWO_WEEK' or et.scale = 'BI_MONTHLY'
                            then
                                case
                                    --Brazil pays bi-weekly but the rate value is monthly value
                                    when e.employment_country = 'BR' then round(et.rate / 2, 2)
                                    else round(et.rate, 2)
                                end
                    end
            --PEO is yearly
            else round(et.rate, 2)
        end as worker_gross_salary,

        coalesce(gpc.scale, et.scale) as worker_salary_scale,

        -- ANNUAL GROSS SALARY
        case
            --EOR contracts with the HOUR scale record the rate in annual value
            when worker_salary_scale = 'HOUR' and e.eor_contract_id is not null then round(et.rate, 2)
            when worker_salary_scale = 'DAY' then round(worker_gross_salary * 252, 2) --1 year = 252 working days
            --No active employment terms with WEEK scale in Mar 26th, 2024
            when worker_salary_scale = 'WEEK' then round(worker_gross_salary * 52.143, 2) --1 year = 52.143 weeks
            when worker_salary_scale = 'TWO_WEEK' or worker_salary_scale = 'BI_MONTHLY' then round(worker_gross_salary * 26.07, 2)--1 year = (52.143 / 2) fortnights
            when worker_salary_scale = 'MONTH' then round(worker_gross_salary * 12, 2) --1 year = 12 months
            when worker_salary_scale = 'YEAR' then round(worker_gross_salary, 2)
        end as worker_annual_gross_salary,

        worker_salary_scale = 'HOUR' as is_hourly_salary,
        coalesce(gpc.pay_currency, et.pay_currency, peo.pay_currency) as worker_pay_currency,
        et.type = 'TERMINATED' as is_worker_terminated,
        et.type = 'ON_LEAVE' as is_worker_on_leave,
        et.type = 'EMPLOYEE_PT' as is_worker_part_time,
        et.type = 'EMPLOYEE_FT' as is_worker_full_time

    from {{ ref('stg_deel_employment__employments') }} as e
        left join employment_term as et
            on e.employment_id = et.employment_id
        left join gp_compensation as gpc
            on e.gp_contract_id = gpc.contract_id
        left join eor_work_hours as eorwh
            on e.eor_contract_id = eorwh.eor_contract_id
        left join peo_contracts as peo
            --PEO contracts have a gp contract id in employment tables
            on e.gp_contract_id = peo.deel_contract_id
),

salary_usd as (
    select
        ct.employment_id,

        -- Gross Salary in USD
--         round(ct.worker_gross_salary / fx_sd.fx_rate, 2) as gross_salary_usd_fx_effective_date,
        round(ct.worker_gross_salary / fx_t.fx_rate, 2) as gross_salary_usd_fx_today,

        -- Annual Gross Salary in USD
--         round(ct.worker_annual_gross_salary / fx_sd.fx_rate, 2) as annual_gross_salary_usd_fx_effective_date,
        round(ct.worker_annual_gross_salary / fx_t.fx_rate, 2) as annual_gross_salary_usd_fx_today

    from contract_terms as ct
--         left join {{ ref('int_forex') }} as fx_sd
--             on
--                 ct.worker_compensation_effective_date = fx_sd.conversion_date
--                 and ct.worker_pay_currency = fx_sd.to_currency
        left join {{ ref('int_forex') }} as fx_t
            on
                current_date() = fx_t.conversion_date
                and ct.worker_pay_currency = fx_t.to_currency
),

final as (
    select
        -- IDs
        ct.employment_id,
        ct.employment_terms_id,
        ct.employee_id,
        ct.contract_id,
        ct.contract_oid,
        ct.legal_entity_id,

        -- Strings
        ct.employment_status,
        ct.employment_term_status,
        ct.job_title,
        ct.scope,
        ct.employment_country,
        ct.employment_state,
        ct.worker_salary_scale,
        ct.worker_pay_currency,

        -- Numerics
        ct.pto_yearly_allowance,
        ct.worker_gross_salary,
        ct.worker_annual_gross_salary,

        -- Gross Salary in USD
--         usd.gross_salary_usd_fx_effective_date,
        usd.gross_salary_usd_fx_today,

        -- Annual Gross Salary in USD
--         usd.annual_gross_salary_usd_fx_effective_date,
        usd.annual_gross_salary_usd_fx_today,

        -- Booleans
        ct.is_hourly_salary,
        ct.is_worker_terminated,
        ct.is_worker_on_leave,
        ct.is_worker_part_time,
        ct.is_worker_full_time,

        -- Dates
        ct.worker_start_date,
        ct.worker_end_date, -- rename to be expected_end_date - see discussion here:https://letsdeel.slack.com/archives/C06H94K2XQW/p1712062795828929?thread_ts=1711495479.374079&cid=C06H94K2XQW
        ct.worker_deel_payroll_start_date,
        ct.worker_compensation_effective_date,
        ct.onboarding_due_date

    from contract_terms as ct
        left join salary_usd as usd
            on ct.employment_id = usd.employment_id
)

select *
from final
