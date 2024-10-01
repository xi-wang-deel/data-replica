with check_dates as (
    select
        date,
        contract_oid,
        is_month_last_day_or_now,
        case
            -- check if the date is today
            when date = current_date then 1
            -- check if the date is the last day of the month
            when date = (date_trunc('month', date) + interval '1 month' - interval '1 day') then 1
            -- otherwise, it should be 0
            else 0
        end as expected_value
    from transformation.contracts.int_contract_activity_daily
    where date > '2024-08-01' -- start the check from august, the month incremental logic is implemented
),

final as (
    select
    date,
    contract_oid,
    is_month_last_day_or_now,
    expected_value,
    case
        when is_month_last_day_or_now = expected_value then 'correct'
        else 'incorrect'
    end as validation_result,
    count(*) as row_count
from check_dates
group by all
)

select *
from final
where validation_result = 'incorrect'
