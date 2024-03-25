-- int_employment_terms.sql


{{
 config(
   materialized = 'table',
   unique_key = '',
   schema = 'contracts',
   tags = ['hourly']
 )
}}

   /*
term_id, -- OK
contracT_id --OK
oid, --OK
contract_type, -- INT_CONTRACTS
start date --OK
end date --OK
salary, --OK
pay_currency, --OK
salary_usd, --OK
annualized_salary_usd,
adjustments,
rate = ??
is_hourly
employment term status --OK
contract status
*/


with gp_compensation as (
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

eor_compensation as (
    select
        c.contract_id,
        sow.work_hours_per_week
    from {{ ref('int_eor_sow') }} as sow
        left join {{ ref('base_eor_contracts') }} as c
            on sow.eor_contract_id = c.eor_contract_id
),

contract_terms as ( --GP EOR and PEO
   select
       et.employment_id,
       et.employment_terms_id,
       coalesce(e.eor_contract_id, e.gp_contract_id, e.peo_contract_id) as contract_id,
       e.contract_oid,
       et.status as employment_term_status,
       et.start_date as worker_start_date,
       et.end_date as worker_end_date,
       e.deel_payroll_start_date,
       coalesce(gpc.effective_date, et.effective_date) as worker_compensation_effective_date,
       e.registered_by_icp_at as registered_by_icp_date,


       -- GROSS SALARY
       case
            when eor_contract_id is not null --EOR contract
                then
                    when et.scale = 'YEAR' then et.rate
                    when et.scale = 'HOUR' then et.rate / (52.143 * eorc.work_hours_per_week) -- 1year = 52.143 weeks
            when gp_contract_id is not null
                then
                    when et.scale = 'YEAR' then et.rate
                    when
       end as worker_rate,



       coalesce(gpc.rate, et.rate) as worker_gross_salary,
       coalesce(gpc.scale, et.scale) as worker_salary_scale,
       case
           when eor_contract_id is not null --EOR contract
               then
                   when coalesce(gpc.scale, et.scale) = 'WEEK' then coalesce(gpc.rate, et.rate) * 52.143 --1 year = 52.143 weeks; no active employment terms with WEEK scale
                   when coalesce(gpc.scale, et.scale) = 'MONTH' then coalesce(gpc.rate, et.rate) * 12 --1 year = 12 months
   --             when et.scale = 'TWO_WEEK' then et.rate * 12 --BR = rate is monthly; other countries is bw | only 636 of 79.9k rows
   --             when et.scale = 'BI_MONTHLY' then et.rate * 6 --BR = rate is monthly; other countries is bw | only 62 of 79.9k rows
                   when coalesce(gpc.scale, et.scale) = 'DAY' then coalesce(gpc.rate, et.rate) * 252 --1 year = 252 working days | only 1 contract (gp)
                   when et.scale = 'YEAR' then et.rate
       end as worker_annua_gross_salary,
       et.scale = 'HOUR' as is_hourly_salary,
       round(coalesce(gpc.rate, et.rate) / fx_sd.fx_rate, 2) as gross_salary_usd_fx_effective_date,
       round(worker_annualized_gross_salary / fx_sd.fx_rate, 2) as annual_gross_salary_usd_fx_effective_date,
       round(coalesce(gpc.rate, et.rate) / fx_t.fx_rate, 2) as gross_salary_usd_fx_today,
       round(worker_annualized_gross_salary / fx_t.fx_rate, 2) as annual_gross_salary_usd_fx_today,
       coalesce(gpc.pay_currency, et.pay_currency) as worker_pay_currency,
       et.type = 'TERMINATED' as is_employment_terminated,
       et.type = 'ON_LEAVE' as is_employment_on_leave,
       et.type as employment_type


   from {{ ref('stg_deel_employment__employments') }} as e
       left join {{ ref('stg_deel_employment__employment_terms') }} as et
           on e.employment_id = et.employment_id
       left join {{ ref('int_forex') }} as fx_sd
           on et.effective_date = fx_sd.conversion_date
           and et.pay_currency = fx_sd.to_currency
       left join {{ ref('int_forex') }} as fx_t
           on current_date() = fx_t.conversion_date
           and et.pay_currency = fx_t.to_currency
       left join gp_compensation as gpc
           on e.gp_contract_id = gpc.contract_id
        left join eor_compensation as eorc
            on e.eor_contract_id = eorc.contract_id
   where et.status = 'ACTIVE'
),


-- contracts as (
--     select
--         contract_oid,
--         contract_type_main
--     from {{ ref('stg_deel_public__contract') }}
-- ),




final as (
   select *
       -- IDs


       -- Strings


       -- Booleans


       -- Dates


   from contract_terms
)


select *
from final

