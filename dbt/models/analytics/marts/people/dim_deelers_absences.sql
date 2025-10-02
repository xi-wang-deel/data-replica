-- dim_deelers_absences.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'data_internal',
        tags = ['daily']
    )
}}


with base_absences as (
    select
        toff.recipient_worker_id as worker_id,
        hc.preferred_name as worker_name,
        hc.manager_preferred_name as manager,
        hc.department_top_level as department_top_level,
        hc.department as department_tier_2,
        hc.finance_department as department_tier_3,
        hc.department_route,
        hc.work_email,
        hc.job_title,
        hc.residence_country,
        toff.pto_status,
        toff.pto_start_date,
        toff.pto_end_date,
        toff.time_off_id,
        datediff('day', toff.pto_start_date, toff.pto_end_date) + 1 as days_out,
        toff.amount as pto_amount,
        round(days_out / 7, 1) as weeks_out,
        round(days_out / 30, 1) as months_out
    from {{ ref('im_time_off') }} as toff
        left join {{ ref('dim_deel_employees_hris_cleaned') }} as hc
            on toff.recipient_worker_id = hc.worker_id
    where
        toff.approval_status = 'APPROVED'
        and toff.pto_start_date is not null
        and toff.pto_end_date is not null
        and hc.worker_status = 'active'
    qualify row_number() over (partition by hc.worker_id, toff.pto_start_date order by toff.pto_end_date desc) = 1
),

business_days as (
    select
        ba.worker_id,
        ba.worker_name,
        ba.manager,
        ba.job_title,
        ba.work_email,
        ba.department_top_level,
        ba.department_tier_2,
        ba.department_tier_3,
        ba.department_route,
        ba.residence_country,
        ba.pto_status,
        ba.pto_start_date,
        ba.pto_end_date,
        ba.time_off_id,
        ba.days_out,
        ba.weeks_out,
        ba.months_out,
        ba.pto_amount,
        count(
            case
                -- Israel/Egypt: Sunday(0) - Thursday(4)
                when
                    ba.residence_country in ('Israel', 'Egypt')
                    and sd.day_of_week_num between 0 and 4 then 1
                -- Standard: Monday(1) - Friday(5)
                when
                    ba.residence_country not in ('Israel', 'Egypt')
                    and sd.day_of_week_num between 1 and 5 then 1
            end
        ) as business_days_out_calculated,
        iff(business_days_out_calculated - ba.pto_amount = 0.5, ba.pto_amount, business_days_out_calculated) as business_days_out,
        case
            when business_days_out <= 5 then 'short'
            when business_days_out <= 20 then 'medium'
            when business_days_out <= 60 then 'long'
            when business_days_out > 60 then 'extended'
        end as leave_duration_category
    from base_absences as ba
        left join {{ ref('sat_date') }} as sd
            on sd.calendar_date between ba.pto_start_date and ba.pto_end_date
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['worker_id', 'pto_start_date']) }} as unique_key,
        worker_id,
        worker_name,
        job_title,
        manager,
        department_top_level,
        department_tier_2,
        department_tier_3,
        department_route,
        residence_country,
        work_email,
        pto_status,
        pto_start_date,
        pto_end_date,
        business_days_out,
        leave_duration_category,
        days_out,
        weeks_out,
        months_out
    from business_days
    where
        days_out > 0
        and pto_start_date >= '2024-01-01'
    order by pto_start_date desc
)

select * from final
