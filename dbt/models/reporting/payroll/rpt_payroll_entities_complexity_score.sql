-- rpt_payroll_entities_complexity_score.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'payroll',
        tags = ['bi_daily']
    )
}}

with get_avg_gp_employees_for_last_3_months as (
    select
        {{ dbt_utils.generate_surrogate_key(['b.legal_entity_id', 'c.cycle_type']) }} as unique_key,
        b.legal_entity_id as legal_entity_id,
        b.legal_entity_name as entity_name,
        a.payroll_legal_entity_country_code as country_code,
        c.cycle_type as cycle_type,
        a.experience_type,
        case
            when c.cycle_type = 'MONTHLY' then 1
            when c.cycle_type = 'WEEKLY' then 1.5
            when c.cycle_type in ('BIMONTHLY', 'BIWEEKLY') then 1.25
        end as frequency_factor,
        avg(a.g2n_total_employees) as average_of_total_employees
    from {{ ref('fact_payroll_cycles') }} as a
        inner join {{ ref('dim_legal_entity') }} as b on a.payroll_legal_entity_id = b.legal_entity_id
        left join {{ ref('dim_payroll_entities') }} as c on a.payroll_legal_entity_id = c.payroll_legal_entity_id
        left join {{ ref('dim_entity_assignments') }} as d on a.payroll_legal_entity_id = d.legal_entity_id
        left join {{ ref('dim_payroll_settings') }} as e on a.payroll_legal_entity_id = e.payroll_legal_entity_id
    where
        a.experience_type in ('GP', 'EOR')
        and b.registration_status = 'READY'
        and b.archived_at is null
        and (
            a.cycle_end_date >= dateadd('month', -3, date_trunc('month', current_date()))
            and a.cycle_end_date < date_trunc('month', current_date()
            )
        )
        and e.is_payroll_entity_setting_active = true
    group by all
),

get_frequency_size_factor as (
    select
        *,
        coalesce(frequency_factor * average_of_total_employees, 0) as frequency_size
    from get_avg_gp_employees_for_last_3_months
),

final as (
    select
        unique_key,
        legal_entity_id,
        entity_name,
        country_code,
        cycle_type,
        experience_type,
        frequency_factor,
        average_of_total_employees,
        frequency_size,
        case
            when experience_type = 'GP'
                then
                    case
                        when frequency_size <= 5 then 1
                        when frequency_size <= 10 then 2
                        when frequency_size <= 15 then 3
                        when frequency_size <= 30 then 4
                        when frequency_size <= 50 then 5
                        when frequency_size <= 100 then 6
                        when frequency_size <= 150 then 7
                        when frequency_size <= 250 then 8
                        when frequency_size <= 350 then 9
                        when frequency_size <= 500 then 10
                        when frequency_size <= 750 then 11
                        when frequency_size <= 1000 then 12
                        when frequency_size <= 1150 then 13
                        when frequency_size <= 1300 then 14
                        when frequency_size <= 1450 then 15
                        when frequency_size <= 1600 then 16
                        when frequency_size <= 1750 then 17
                        when frequency_size <= 2000 then 18
                        when frequency_size <= 2500 then 19
                        when frequency_size > 2500 then 20
                    end
            when experience_type = 'EOR' then
                case
                    when frequency_size <= 10 then 1
                    when frequency_size <= 20 then 2
                    when frequency_size <= 50 then 3
                    when frequency_size <= 100 then 4
                    when frequency_size <= 250 then 5
                    when frequency_size <= 500 then 7
                    when frequency_size <= 750 then 8
                    when frequency_size <= 1000 then 10
                    when frequency_size <= 1300 then 11
                    when frequency_size <= 1600 then 12
                    when frequency_size <= 1800 then 13
                    when frequency_size <= 2000 then 14
                    when frequency_size > 2000 then 15
                end
        end as entity_complexity_score
    from get_frequency_size_factor
)

select *
from final
