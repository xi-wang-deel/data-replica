with contracts_activity_dates as (

    select
        contract_id,
        min(case when is_contract_created = true then date end) as created_at,
        min(case when is_worker_signature_completed_on_date = true then date end) as worker_signed_at,
        min(case when is_client_signature_completed_on_date = true then date end) as client_signed_at,
        min(case when is_first_day_of_work = true then date end) as start_date,
        min(case when is_terminated = true then date end) as termination_end_date,
        min(case when is_contract_ended = true then date end) as end_date
    from transformation.contracts.int_all_contracts_activity
    group by 1

),

-- Filter out known cases of contracts missing from specific datasets
contracts_filtered as (

    select c.*
    from ANALYTICS.DBT_CONTRACTS.DIM_CONTRACTS as c
    left join TRANSFORMATION.DBT.CONTRACT_PARITY_KNOWN_EXCEPTIONS as k
    on c.contract_id = k.contract_id
    where k.contract_id is null

)


-- Add dummy subquery to make sure that the DAG runs and sends results at a regular interval.
-- Remove this once alert is properly deployed to a public channel.
select
    null as contract_id,
    'dummy' as mismatching_value,
    null as dim_contracts_value,
    null as int_all_contracts_activity_value,
    null as dim_eor_contracts_value,
    null as peo_contracts_value

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'created_at' as mismatching_value,
    c.created_at::date as dim_contracts_value,
    act.created_at::date as int_all_contracts_activity_value,
    eor.created_at::date as dim_eor_contracts_value,
    peo.created_at::date as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join analytics.dbt_eor.dim_eor_contracts as eor
on c.contract_id = eor.contract_id
full outer join analytics.dbt_deel_peo.peo_contracts as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.created_at::date, '2100-01-01'),
                 iff(c.end_date between c.created_at::date
                        and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                        coalesce(act.created_at, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor', coalesce(eor.created_at::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo', coalesce(peo.created_at::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'worker_signed_at' as mismatching_value,
    c.worker_signed_at::date as dim_contracts_value,
    act.worker_signed_at::date as int_all_contracts_activity_value,
    eor.employee_sign_ea_at::date as dim_eor_contracts_value,
    peo.worker_signed_at::date as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join analytics.dbt_eor.dim_eor_contracts as eor
on c.contract_id = eor.contract_id
full outer join analytics.dbt_deel_peo.peo_contracts as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.worker_signed_at::date, '2100-01-01'),
                 iff(c.worker_signed_at between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.worker_signed_at, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor', coalesce(eor.employee_sign_ea_at::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo', coalesce(peo.worker_signed_at::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'client_signed_at' as mismatching_value,
    c.client_signed_at::date as dim_contracts_value,
    act.client_signed_at::date as int_all_contracts_activity_value,
    eor.client_sign_sow_at::date as dim_eor_contracts_value,
    peo.client_signed_at::date as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join analytics.dbt_eor.dim_eor_contracts as eor
on c.contract_id = eor.contract_id
full outer join analytics.dbt_deel_peo.peo_contracts as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.client_signed_at::date, '2100-01-01'),
                 iff(c.client_signed_at between c.created_at::date
                        and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                        coalesce(act.client_signed_at, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor', coalesce(eor.client_sign_sow_at::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo', coalesce(peo.client_signed_at::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'start_date' as mismatching_value,
    c.start_date as dim_contracts_value,
    act.start_date as int_all_contracts_activity_value,
    eor.actual_start_date as dim_eor_contracts_value,
    peo.start_date as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join analytics.dbt_eor.dim_eor_contracts as eor
on c.contract_id = eor.contract_id
full outer join analytics.dbt_deel_peo.peo_contracts as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.start_date::date, '2100-01-01'),
                 iff(c.start_date between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.start_date::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor', coalesce(eor.actual_start_date::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo', coalesce(peo.start_date::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'termination_end_date' as mismatching_value,
    c.termination_end_date as dim_contracts_value,
    act.termination_end_date as int_all_contracts_activity_value,
    eor.termination_end_date as dim_eor_contracts_value,
    peo.termination_end_date as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join analytics.dbt_eor.dim_eor_contracts as eor
on c.contract_id = eor.contract_id
full outer join analytics.dbt_deel_peo.peo_contracts as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.termination_end_date::date, '2100-01-01'),
                 iff(c.end_date between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.termination_end_date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor', coalesce(eor.termination_end_date::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo', coalesce(peo.termination_end_date::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)

union all

select
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    'end_date' as mismatching_value,
    c.end_date as dim_contracts_value,
    act.end_date as int_all_contracts_activity_value,
    eor.end_date as dim_eor_contracts_value,
    peo.end_date as peo_contracts_value
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join analytics.dbt_eor.dim_eor_contracts as eor
on c.contract_id = eor.contract_id
full outer join analytics.dbt_deel_peo.peo_contracts as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.end_date::date, '2100-01-01'),
                 iff(c.end_date between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.end_date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor', coalesce(eor.end_date::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo', coalesce(peo.end_date::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)