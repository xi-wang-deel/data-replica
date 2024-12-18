-- fact_workers_daily_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
) }}

-- Creating Date Spine
with date_base as (
    select
        date as base_date,
        date_trunc(month, date) as base_month,
        date_trunc(quarter, date) as base_quarter,
        date_trunc(year, date) as base_year,
        last_day_of_month,
        last_day_of_quarter,
        last_day_of_year
    from {{ ref('int_date') }}
    where
        date between '2018-01-01' and add_months(current_date, 6)
),

deelers_data as (
    select
        deel_workers_hris_id,
        legal_entity_name,
        contract_oid,
        contract_id,
        contract_type_main,
        worker_id,
        hr_business_partner,
        dept_head,
        base_annual_compensation,
        round(coalesce(et_annualized_compensation_estimated_usd, estimated_usd_base_annual_compensation, 0) / 12, 2)
            as monthly_compensation_estimated_usd,
        coalesce(target_bonus_annual_amount_estimated_usd, 0) / 12 as on_target_bonus_monthly_usd,
        coalesce(target_commission_amount_estimated_usd, 0) / 12 as on_target_commission_monthly_usd,
        contract_country_code,
        contract_country,
        nationality,
        et_compensation_rate,
        et_annualized_compensation_estimated,
        et_compensation_rate_usd,
        et_annualized_compensation_estimated_usd,
        target_annual_bonus,
        on_target_commission,
        start_date,
        contract_start_date,
        completion_date,
        department_top_level,
        business_control,
        parent_department,
        department,
        finance_department,
        department_tier_2,
        department_tier_3,
        department_tier_4,
        department_tier_5,
        department_tier_6,
        is_manager,
        job_title,
        termination_end_date,
        et_effective_from,
        et_effective_to,
        is_future_contract,
        acquired_org,
        equal_null(min(et_effective_from) over (partition by contract_oid), et_effective_from) as is_first_amendment
    from {{ ref('dim_deel_employees_hris') }}

),

costs_rates as (
    select
        country_code,
        flc_multiplier as worker_flc_multiplier,
        estimated_employer_payroll_cost,
        annual_benefits_plan_cost_usd
    from {{ ref('dim_country_cost_grid') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['dd.contract_oid', 'd.base_date']) }} as unique_key,
        d.base_date,
        d.base_month,
        d.base_quarter,
        d.base_year,
        dd.*,
        coalesce(
            date_trunc(month, coalesce(dd.completion_date, dd.termination_end_date)) = d.base_month,
            false
        ) as was_terminated_this_month,
        coalesce(
            date_trunc(quarter, coalesce(dd.completion_date, dd.termination_end_date)) = d.base_quarter,
            false
        ) as was_terminated_this_quarter,
        coalesce(
            date_trunc(year, coalesce(dd.completion_date, dd.termination_end_date)) = d.base_year,
            false
        ) as was_terminated_this_year,
        date_trunc(month, dd.start_date) = d.base_month as was_hired_this_month,
        date_trunc(quarter, dd.start_date) = d.base_quarter as was_hired_this_quarter,
        date_trunc(year, dd.start_date) = d.base_year as was_hired_this_year,
        d.base_date = dd.start_date as was_hired_this_day,
        coalesce(d.base_date = coalesce(dd.completion_date, dd.termination_end_date), false) as was_terminated_this_day,
        max(coalesce(
            dd.contract_start_date <= d.base_date
            and coalesce(least(dd.completion_date, dd.termination_end_date) > d.base_date, true)
            and d.base_date = d.last_day_of_month,
            false
        )) over (partition by dd.contract_oid, d.base_month) as was_active_last_day_of_month,
        max(coalesce(
            dd.contract_start_date <= d.base_date
            and coalesce(least(dd.completion_date, dd.termination_end_date) > d.base_date, true)
            and d.base_date = d.last_day_of_quarter,
            false
        )) over (partition by dd.contract_oid, d.base_quarter) as was_active_last_day_of_quarter,
        max(coalesce(
            dd.contract_start_date <= d.base_date
            and coalesce(least(dd.completion_date, dd.termination_end_date) > d.base_date, true)
            and d.base_date = d.last_day_of_year,
            false
        )) over (partition by dd.contract_oid, d.base_year) as was_active_last_day_of_year,
        dd.contract_start_date <= d.base_month
        and coalesce(least(dd.completion_date, dd.termination_end_date) > d.base_month, true) as was_active_first_day_of_month,
        dd.contract_start_date <= d.base_quarter
        and coalesce(least(dd.completion_date, dd.termination_end_date) > d.base_quarter, true) as was_active_first_day_of_quarter,
        dd.contract_start_date <= d.base_year
        and coalesce(least(dd.completion_date, dd.termination_end_date) > d.base_year, true) as was_active_first_day_of_year,
        (was_active_last_day_of_month and was_active_first_day_of_month) as was_active_whole_month,
        (was_active_last_day_of_quarter and was_active_first_day_of_quarter) as was_active_whole_quarter,
        (was_active_last_day_of_year and was_active_first_day_of_year) as was_active_whole_year,
        coalesce(lead(dd.job_title) over (partition by dd.contract_oid order by d.base_date desc) != dd.job_title, false)
            as was_job_title_changed_this_day,
        coalesce(lead(dd.job_title) over (partition by dd.contract_oid, d.base_month order by d.base_month desc) != dd.job_title, false)
            as was_job_title_changed_this_month,
        coalesce(lead(dd.job_title) over (partition by dd.contract_oid, d.base_quarter order by d.base_quarter desc) != dd.job_title, false)
            as was_job_title_changed_this_quarter,
        coalesce(lead(dd.job_title) over (partition by dd.contract_oid, d.base_year order by d.base_year desc) != dd.job_title, false)
            as was_job_title_changed_this_year,
        (lower(dd.job_title) like any ('%president%', '%director%', '%head%')) as is_key_hire,
        dd.monthly_compensation_estimated_usd + dd.on_target_bonus_monthly_usd + dd.on_target_commission_monthly_usd as ote_usd,
        case when dd.contract_type_main != 'ic' then cr.worker_flc_multiplier else 1 end as flc_multiplier,
        case
            when dd.contract_type_main != 'ic'
                then
                    round(coalesce(cr.annual_benefits_plan_cost_usd, 0) / 12, 2)
            else 0
        end as monthly_benefits_plan_cost_usd,
        (ote_usd * flc_multiplier + monthly_benefits_plan_cost_usd) as worker_cost_usd_estimated,
        row_number() over (partition by dd.contract_oid order by d.base_date desc) = 1
        and (dd.termination_end_date is not null or dd.completion_date is not null) as is_last_row,
        coalesce(dd.et_effective_from > d.base_date, false) as is_amendment_extrapolated


    from date_base as d
        inner join deelers_data as dd
            on
                (
                    (
                        d.base_date between date(dd.contract_start_date) and least(
                            coalesce(dd.completion_date, dd.termination_end_date, current_date), current_date
                        )
                    )
                    and (
                        coalesce(dd.et_effective_to, current_date) >= d.base_date and dd.is_first_amendment = true
                        or (
                            (d.base_date between dd.et_effective_from and coalesce(dd.et_effective_to, current_date))
                            and dd.is_first_amendment = false
                        )
                    )
                    and dd.is_future_contract = false
                )
                or (d.base_date = date(dd.contract_start_date) and dd.is_future_contract = true and dd.et_effective_to is null)
        left join costs_rates as cr
            on dd.contract_country_code = cr.country_code
)

select *
from final
