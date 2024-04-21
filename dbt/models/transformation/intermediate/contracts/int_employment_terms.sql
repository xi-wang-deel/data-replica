-- int_employment_terms.sql

{{
 config(
   materialized = 'table',
   unique_key = 'employment_id',
   schema = 'contracts',
   tags = ['hourly']
 )
}}

with employment_term as ( -- CTE for PEO, GP and EOR contracts data
    select
        employment_id,
        employment_terms_id,
        status as employment_term_status,
        start_date as actual_start_date,
        job_title,
        scope,
        end_date as expected_end_date,
        scale,
        rate,
        pay_currency,
        type
    from {{ ref('stg_deel_employment__employment_terms') }} as et
    --getting the most recent employment terms. Employment term table stores old terms
    qualify row_number() over (partition by employment_id order by effective_date desc) = 1
),

/*
    CTE to get the most recent gp contract dimensions to fix the gp employment term data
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
    group by dc.contract_id
),

/*
    CTE to get contract ID for EORs and work hours per week
     for salary calculation
 */
eor_work_hours as (
    select
        sow.eor_contract_id,
        eorc.contract_id,
        sow.work_hours_per_week
    from {{ ref('int_eor_sow') }} as sow
        left join {{ ref('stg_deel_public__eor_contracts') }} as eorc
            on sow.eor_contract_id = eorc.eor_contract_id
    where sow.status = 'active'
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
    CTE with information for EOR, PEO and GP contracts
 */

contract_terms as (
    select
        et.employment_id,
        eorwh.eor_contract_id,
        e.gp_contract_id,
        peo.deel_contract_id,
        coalesce(eorwh.contract_id, e.gp_contract_id) as contract_id,
        et.job_title,
        et.scope as worker_scope,
        et.actual_start_date,
        e.employment_country,
        eorwh.work_hours_per_week,
        coalesce(gpc.scale, et.scale) as worker_salary_scale,
        coalesce(gpc.rate, et.rate) as worker_salary_rate,
        worker_salary_scale = 'HOUR' as is_hourly_salary,
        coalesce(gpc.pay_currency, et.pay_currency, peo.pay_currency) as worker_pay_currency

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

/*
    CTE with IC employment terms data
 */

latest_ic_work_statement_info as (
    select
        ws.contract_id,
        c.contract_type,
        ws.rate as worker_salary_rate,
        ws.cycle_scale as worker_salary_scale,
        ws.scale,
        ws.currency as worker_pay_currency,
        ws.effective_date as actual_start_date,
        ws.scale = 'hourly' as is_hourly_salary,
        ws.job_title_name as job_title,
        ws.scope as worker_scope
    from {{ ref('int_work_statements') }} as ws
        left join {{ ref('stg_deel_public__contract') }} as c
            on ws.contract_id = c.contract_id
    where c.contract_type_main = 'ic'
    -- getting the latest salary for each contract
    qualify row_number() over (partition by ws.contract_id order by ws.created_at desc) = 1
),

union_all_contracts as (
    select
        contract_id,
        job_title,
        worker_scope,
        actual_start_date,
        worker_salary_rate,
        worker_salary_scale,
        is_hourly_salary,
        worker_pay_currency
    from contract_terms
    union all
    select
        contract_id,
        job_title,
        worker_scope,
        actual_start_date,
        worker_salary_rate,
        worker_salary_scale,
        is_hourly_salary,
        worker_pay_currency
    from latest_ic_work_statement_info
),

/*
    CTEs with gross and annual salary, in local currency and USD, for all contract types
 */

gp_eor_peo_salary as (
    select
        contract_id,
        worker_pay_currency,

        -- GROSS SALARY (rate)
        case
            when eor_contract_id is not null --EOR contract
                then
                    case
                        --EOR contracts with the HOUR scale record the rate in annual value
                        when worker_salary_scale = 'HOUR' then round(worker_salary_rate / (52.143 * work_hours_per_week), 2) -- 1year = 52.143 weeks
                        else round(worker_salary_rate, 2)
                    end
            when (gp_contract_id is not null and deel_contract_id is null) -- selecting only GP contracts
                then
                    case
                        --Brazil pays bi-weekly but the rate value is monthly value
                        when (worker_salary_scale = 'TWO_WEEK' or worker_salary_scale = 'BI_MONTHLY') and employment_country = 'BR' then round(worker_salary_rate / 2, 2)
                        else round(worker_salary_rate, 2)
                    end
            --PEO is yearly only
            else round(worker_salary_rate, 2)
        end as worker_gross_salary,

        -- ANNUAL GROSS SALARY
        case
            --EOR contracts with the HOUR scale record the rate in annual value
            when worker_salary_scale = 'HOUR' and eor_contract_id is not null then round(worker_salary_rate, 2)
            when worker_salary_scale = 'DAY' then round(worker_gross_salary * 252, 2) --1 year = 252 working days
            --No active employment terms with WEEK scale, queried at Mar 26th, 2024, but left the code here in case have future records
            when worker_salary_scale = 'WEEK' then round(worker_gross_salary * 52.143, 2) --1 year = 52.143 weeks
            when (worker_salary_scale = 'TWO_WEEK' or worker_salary_scale = 'BI_MONTHLY') then round(worker_gross_salary * 26.07, 2)--1 year = (52.143 / 2) fortnights
            when worker_salary_scale = 'MONTH' then round(worker_gross_salary * 12, 2) --1 year = 12 months
            when worker_salary_scale = 'YEAR' then round(worker_gross_salary, 2)
            else null
        end as worker_annual_gross_salary

    from contract_terms
),

ic_salary as (
    select
        contract_id,
        worker_pay_currency,

        -- GROSS SALARY (rate)
        worker_salary_rate as worker_gross_salary,

        -- ANNUAL GROSS SALARY
        case
            when contract_type = 'ongoing_time_based'
                then
                    case
                        when worker_salary_scale = 'monthly' then round(worker_salary_rate * 12, 2) --1 year = 12 months
                        when worker_salary_scale = 'weekly' then round(worker_salary_rate * 52.143, 2) --1 year = 52.143 weeks
                        when (worker_salary_scale = 'semimonthly' or worker_salary_scale = 'biweekly') then round(worker_salary_rate * 52.143/2, 2) --1 year = 52.143 weeks
                        else null
                    end
            else null -- other types of CI contracts have a variable salary, depending, for example, on the tasks and working hours
        end as worker_annual_gross_salary

    from latest_ic_work_statement_info
),

union_all_salaries as (
    select
        contract_id,
        worker_pay_currency,
        worker_gross_salary,
        worker_annual_gross_salary
    from gp_eor_peo_salary
    union all
    select
        contract_id,
        worker_pay_currency,
        worker_gross_salary,
        worker_annual_gross_salary
    from ic_salary
),

salary_usd as (
    select
        union_all_salaries.contract_id,
        round(union_all_salaries.worker_gross_salary / fx_t.fx_rate, 2) as worker_gross_salary_usd,
        round(union_all_salaries.worker_annual_gross_salary / fx_t.fx_rate, 2) as worker_annual_gross_salary_usd

    from union_all_salaries
        left join {{ ref('int_forex') }} as fx_t
            on
                current_date() = fx_t.conversion_date
                and union_all_salaries.worker_pay_currency = fx_t.to_currency
),

/*
    End of CTEs with salary calculations
 */

final as (
    select
        -- IDs
        c.contract_oid,
        contracts.contract_id,

        -- Strings
        contracts.job_title,
        contracts.worker_scope,
        contracts.worker_salary_rate,
        contracts.worker_salary_scale,
        contracts.worker_pay_currency,
        c.days_to_start_bucket,

        -- Numerics
        c.days_to_start,
        salary.worker_gross_salary,
        salary_usd.worker_gross_salary_usd,
        salary.worker_annual_gross_salary,
        salary_usd.worker_annual_gross_salary_usd,

        -- Booleans
        contracts.is_hourly_salary,
        c.completion_date is not null as is_definite_contract,

        -- Dates
        contracts.actual_start_date,
        c.initial_effective_date::date as initial_effective_date,
        c.completion_date::date as expected_end_date,
        c.completed_at::date as actual_end_date,
        c.signed_completion_date

    from union_all_contracts as contracts
        left join {{ ref('stg_deel_public__contract') }} as c
            on contracts.contract_id = c.contract_id
        left join union_all_salaries as salary
            on contracts.contract_id = salary.contract_id
        left join salary_usd as salary_usd
            on contracts.contract_id = salary_usd.contract_id
)

select *
from final
