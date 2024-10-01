with incremental_metrics as (
    select
        date,
        count(distinct contract_id) as active_contract_count
    from transformation.contracts.int_contract_activity_daily
    where contract_type_main is not null
    and date between '2024-01-01' and current_date()
    and is_active
    group by 1
),

source_metrics as (
    select
        d.date,
        count(distinct c.contract_id) as active_contract_count
    from analytics.utils.dim_date as d
        inner join transformation.contracts.int_contract_milestone_dates as c
            on d.date between date(c.activated_at) and coalesce(date(c.deactivated_at), current_date)
    where c.contract_type_main is not null
    and d.date between '2024-01-01' and current_date()
    group by 1
),

final as (
    select
        coalesce(sm.date, im.date) as date,
        coalesce(sm.active_contract_count, 0) as source_active_contract_count,
        coalesce(im.active_contract_count, 0) as int_active_contract_count,
        source_active_contract_count - int_active_contract_count as diff
    from
        source_metrics sm
        full outer join incremental_metrics im
            using(date)
)

select *
from final
where abs(diff) > 50
order by abs(diff) desc
