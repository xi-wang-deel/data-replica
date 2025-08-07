
{{ config(
    severity = 'warn',
    meta = {'slack_channel_id': 'C07K2U9SP2N'},
    enabled = false
) }}

-- Return all instances where the Contract Last Work date is different across multiple tables for a single contract
-- This is not intended and should be treated as a data error.

with contracts_activity_dates as (

    select
        date as last_date_of_work,
        contract_id,
        contract_type_main
    from {{ ref('int_contract_activity_daily') }}
    where is_last_day_of_work = true

),

-- Filter out known cases of contracts missing from specific datasets
contracts_filtered as (

    select c.*
    from {{ ref('dim_contracts') }} as c
    left join {{ ref('contract_parity_known_exceptions') }} as k
    on c.contract_id = k.contract_id
    where k.contract_id is null

)

select
    coalesce(c.contract_id, act.contract_id) as contract_id,
    coalesce(
        c.contract_type_main, act.contract_type_main
    ) as contract_type_main,
    c.hris_termination_last_date_of_work,
    act.last_date_of_work
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.hris_termination_last_date_of_work::date, '2100-01-01'),
                 iff(c.hris_termination_last_date_of_work between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.last_date_of_work::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or act.contract_id is not null)
