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

org_structure as (
    select
        *,
        case
            when department_tier_3 = 'Customer Support & Services' or department_tier_2 = 'Customer Support & Services' -- CSS got renamed to CE but we want to backfill this on the ops side
                then 'Customer Experience'
            when department_tier_3 in ('FinTech Operations', 'FinTech')
                then 'FinTech' -- this used to be split into Payment Ops/FinTech Support but have been combined into one
            when department_tier_2 in ('Customer Operations', 'Operations')
                then nullif(department_tier_3, '')
            when department_tier_2 in ('Safeguard Global', 'Safeguard Pay')
                then 'Payroll Operations'
            else nullif(department_tier_2, '')
        end as ops_department,
        min(dbt_valid_from) over (partition by hris_profile_id) as first_record_at,
        max(dbt_valid_from) over (partition by hris_profile_id) as last_record_at,
        dbt_valid_from = first_record_at as is_first_record,
        dbt_valid_from = last_record_at as is_last_record,
        row_number() over (partition by hris_profile_id, date_trunc(day, dbt_valid_from) order by dbt_valid_from desc) = 1 as is_last_record_of_day -- to remove changes done twice at the same day, probably caused by human error
    from {{ ref('departments_snapshot') }}
),

managers_info as (
    select
        *,
        min(dbt_valid_from) over (partition by hris_profile_id) as first_record_at,
        max(dbt_valid_from) over (partition by hris_profile_id) as last_record_at,
        dbt_valid_from = first_record_at as is_first_record,
        dbt_valid_from = last_record_at as is_last_record,
        row_number() over (partition by hris_profile_id, date_trunc(day, dbt_valid_from) order by dbt_valid_from desc) = 1 as is_last_record_of_day -- to remove changes done twice at the same day, probably caused by human error

    from {{ ref('managers_snapshot') }}
),

deelers_data as (
    select
        hris_profile_id,
        deel_workers_hris_id,
        preferred_name,
        legal_entity_name,
        contract_oid,
        contract_id,
        contract_type_main,
        worker_id,
        work_email,
        hr_business_partner,
        dept_head,
        base_annual_compensation,
        base_pay_currency,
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
        is_manager,
        job_title,
        termination_type,
        termination_impact,
        termination_end_date,
        et_effective_from,
        et_effective_to,
        is_future_contract,
        acquired_org,
        region,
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
        initcap(lower(trim(
        /* 4) collapse multiple spaces to one */
            regexp_replace(
            /* 3) remove all commas */
                regexp_replace(
                /* 2) replace '&' with 'and' */
                    regexp_replace(
                    /* 1) remove unwanted tokens */
                        dd.job_title,
                        '(\\b(Senior|Junior|I|II|lI|l|APAC|EMEA|Americas|NAM|US|MM|SMB|ENT|Ghostbuster|Associate|/|Enterprise)\\b)',
                        '',
                        1,
                        0,
                        'i'
                    ),
                    '&',
                    'and',
                    1,
                    0,
                    'i'
                ),
                ',',
                ''
            )
        ))) as simplified_job_title,
        hc.division,
        org.department_top_level,
        ddl.parent_department,
        org.department,
        org.finance_department,
        org.department_tier_2,
        org.department_tier_3,
        org.department_tier_4,
        org.department_tier_5,
        org.department_tier_6,
        org.department_route,
        org.ops_department,
        subteam.subteam as ops_subteam,
        ddl.control_mapping as business_control,
        hc.residence_country,
        mi.manager_preferred_name,
        mi.manager_work_email,
        mi.manager_route,
        coalesce(d.base_date = coalesce(dd.completion_date, dd.termination_end_date), false) as was_terminated_this_day,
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
        max(coalesce(
            dd.contract_start_date <= d.base_date
            and coalesce(least(dd.completion_date, dd.termination_end_date) > d.base_date, true)
            and d.base_date = d.last_day_of_month
            and d.base_date <= current_date,
            false
        )) over (partition by dd.worker_id, d.base_month) as was_active_last_day_of_month,
        max(coalesce(
            dd.contract_start_date <= d.base_date
            and coalesce(least(dd.completion_date, dd.termination_end_date) > d.base_date, true)
            and d.base_date = d.last_day_of_quarter
            and d.base_date <= current_date,
            false
        )) over (partition by dd.worker_id, d.base_quarter) as was_active_last_day_of_quarter,
        max(coalesce(
            dd.contract_start_date <= d.base_date
            and coalesce(least(dd.completion_date, dd.termination_end_date) > d.base_date, true)
            and d.base_date = d.last_day_of_year
            and d.base_date <= current_date,
            false
        )) over (partition by dd.worker_id, d.base_year) as was_active_last_day_of_year,
        dd.contract_start_date <= d.base_month
        and coalesce(least(dd.completion_date, dd.termination_end_date) > d.base_month, true)
        and d.base_date <= current_date as was_active_first_day_of_month,
        dd.contract_start_date <= d.base_quarter
        and coalesce(least(dd.completion_date, dd.termination_end_date) > d.base_quarter, true)
        and d.base_date <= current_date as was_active_first_day_of_quarter,
        dd.contract_start_date <= d.base_year
        and coalesce(least(dd.completion_date, dd.termination_end_date) > d.base_year, true)
        and d.base_date <= current_date as was_active_first_day_of_year,
        (was_active_last_day_of_month and was_active_first_day_of_month) as was_active_whole_month,
        (was_active_last_day_of_quarter and was_active_first_day_of_quarter) as was_active_whole_quarter,
        (was_active_last_day_of_year and was_active_first_day_of_year) as was_active_whole_year,
        coalesce(lead(dd.job_title) over (partition by dd.worker_id order by d.base_date desc) != dd.job_title, false)
            as was_job_title_changed_this_day,
        coalesce(lead(mi.manager_preferred_name) over (partition by dd.worker_id order by d.base_date desc) != mi.manager_preferred_name, false)
            as was_manager_changed_this_day,
        coalesce(lead(org.department_route) over (partition by dd.worker_id order by d.base_date desc) != org.department_route, false)
            as was_department_route_changed_this_day,
        (lower(dd.job_title) like any ('%president%', '%director%', '%head%')) as is_key_hire,
        dd.monthly_compensation_estimated_usd + dd.on_target_bonus_monthly_usd + dd.on_target_commission_monthly_usd as ote_usd,
        case when dd.contract_type_main != 'ic' then cr.worker_flc_multiplier else 1 end as flc_multiplier,
        case
            when dd.contract_type_main != 'ic'
                then
                    round(coalesce(cr.annual_benefits_plan_cost_usd, 0) / 12, 2)
            else 0
        end as monthly_benefits_plan_cost_usd,
        row_number() over (partition by dd.worker_id order by d.base_date desc) = 1
        and (dd.termination_end_date is not null or dd.completion_date is not null) as is_last_row,
        coalesce(dd.et_effective_from > d.base_date, false) as is_amendment_extrapolated,
        iff(d.base_date = current_date and was_terminated_this_day = false and dd.is_future_contract = false, true, false) as is_active_today

    from date_base as d
        inner join deelers_data as dd
            on
                (
                    (
                        d.base_date between date(dd.contract_start_date) and
                        case
                            when dd.contract_type_main = 'cmod' and coalesce(dd.completion_date, dd.termination_end_date) is null then '2025-01-23' -- Date when workers' contracts were converted from CMOD. Informed by Neal Duggleby
                            else
                                least(
                                    coalesce(dd.completion_date, dd.termination_end_date, current_date), current_date
                                )
                        end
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
        left join org_structure as org
            on
                dd.hris_profile_id = org.hris_profile_id
                and (
                    (
                        org.is_first_record = true
                        and coalesce(date_trunc(day, org.dbt_valid_to), dateadd(day, 1, current_date)) > d.base_date
                        and not dd.is_future_contract
                    )
                    or
                    (
                        org.is_first_record = false and date_trunc(day, org.dbt_valid_from) <= d.base_date
                        and (date_trunc(day, org.dbt_valid_to) is null or date_trunc(day, org.dbt_valid_to) > d.base_date)
                        and not dd.is_future_contract
                        and org.is_last_record_of_day
                    )
                    or
                    (
                        dd.is_future_contract and org.is_last_record
                    )
                )
        left join managers_info as mi
            on
                dd.hris_profile_id = mi.hris_profile_id
                and (
                    (
                        mi.is_first_record = true
                        and coalesce(date_trunc(day, mi.dbt_valid_to), dateadd(day, 1, current_date)) > d.base_date
                        and not dd.is_future_contract
                    )
                    or
                    (
                        mi.is_first_record = false and date_trunc(day, mi.dbt_valid_from) <= d.base_date
                        and (date_trunc(day, mi.dbt_valid_to) is null or date_trunc(day, mi.dbt_valid_to) > d.base_date)
                        and not dd.is_future_contract
                        and mi.is_last_record_of_day
                    )
                    or
                    (
                        dd.is_future_contract and mi.is_last_record
                    )

                )
        left join {{ ref('dim_department_lookup') }} as ddl
            on lower(org.department) = lower(ddl.department_hr)
        left join {{ ref('dim_deel_employees_hris_cleaned') }} as hc
            on dd.worker_id = hc.worker_id
        left join {{ ref('stg_google_sheets_deel__deel_employee_subteam_mapping') }} as subteam
            on
                dd.work_email = subteam.deel_work_email
                and org.ops_department = subteam.ops_department
                and d.base_date between subteam.effective_from and subteam.effective_to
)

select
    *,
    round((ote_usd * flc_multiplier + monthly_benefits_plan_cost_usd), 2) as worker_cost_usd_estimated,
    max(was_department_route_changed_this_day) over (partition by worker_id, base_month) as was_department_route_changed_this_month,
    max(was_department_route_changed_this_day) over (partition by worker_id, base_quarter) as was_department_route_changed_this_quarter,
    max(was_department_route_changed_this_day) over (partition by worker_id, base_year) as was_department_route_changed_this_year,
    max(was_job_title_changed_this_day) over (partition by worker_id, base_month) as was_job_title_changed_this_month,
    max(was_job_title_changed_this_day) over (partition by worker_id, base_quarter) as was_job_title_changed_this_quarter,
    max(was_job_title_changed_this_day) over (partition by worker_id, base_year) as was_job_title_changed_this_year,
    max(was_manager_changed_this_day) over (partition by worker_id, base_month) as was_manager_changed_this_month,
    max(was_manager_changed_this_day) over (partition by worker_id, base_quarter) as was_manager_changed_this_quarter,
    max(was_manager_changed_this_day) over (partition by worker_id, base_year) as was_manager_changed_this_year

from final
