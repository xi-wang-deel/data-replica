-- Email daily (only if contains data, currently empty) 6am UK
-- tom.inoue@deel.com, julia.mateos@deel.com, manouri.Adikaram@honan.com.au

with snapshot_changes as (
    select
        contract_oid,
        dbt_valid_from,
        dbt_valid_to,
        status,
        benefit_start_date,
        confirmed_benefit_end_date,
        health_plan, 
        case when lag(coalesce(status, '')) over (partition by contract_oid order by dbt_valid_from) 
            != coalesce(status, '') then 'status_changed' end as change_status,
        case when lag(coalesce(benefit_start_date, '1900-01-01')) over (partition by contract_oid order by dbt_valid_from) 
            != coalesce(benefit_start_date, '1900-01-01') then 'start_date_changed' end as change_start,
        case when lag(coalesce(confirmed_benefit_end_date, '1900-01-01')) over (partition by contract_oid order by dbt_valid_from) 
            != coalesce(confirmed_benefit_end_date, '1900-01-01') then 'end_date_changed' end as change_end,
        case when lag(coalesce(health_plan, '')) over (partition by contract_oid order by dbt_valid_from) 
            != coalesce(health_plan, '') then 'health_plan_changed' end as change_health_plan
    from dbt_eor.dim_eor_healthcare_enrolments e
    -- GU Health
    where 
        dbt_valid_to is null
        and employment_country = 'AU'
        and eor_type in ('deel', 'affiliate')
        and health_provider ilike '%GU Health%'
),
  
all_changes as (
    select
        contract_oid,
        array_cat(
            array_cat(
                array_cat(array_agg(distinct change_status), array_agg(distinct change_start)), 
            array_agg(distinct change_end)), 
        array_agg(distinct change_health_plan)) as arr_changes
    from snapshot_changes
    -- Python string format
    where {interval_filter}
    group by 1    
)
  
select
    sc.contract_oid,
    sc.status,
    sc.benefit_start_date,
    sc.confirmed_benefit_end_date,
    sc.health_plan,
    iff((select count(*) from dbt_eor.dim_eor_healthcare_enrolments where contract_oid = sc.contract_oid) = 1, 'new_employee', 'updated_employee') as change_type,
    case when array_size(ac.arr_changes) = 0 then null else ac.arr_changes end as updated_employee_changes,
    sc.dbt_valid_from::date as change_date
from 
    snapshot_changes sc
    left join all_changes ac
        on sc.contract_oid = ac.contract_oid
where 
    sc.dbt_valid_to is null
    -- Python string format
    and {interval_filter}
order by sc.dbt_valid_from desc