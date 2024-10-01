
{{ config(
    severity = 'warn',
    meta = {'slack_channel_id': 'C07K2U9SP2N'}
) }}

-- Return all instances where the Client Signature date is different across multiple tables for a single contract
-- This is not intended and should be treated as a data error.

with contracts_activity_dates as (

    select
        date as client_signed_at,
        contract_id,
        contract_type_main
    from {{ ref('int_contract_activity_daily') }}
    where is_client_signature_completed_on_date = true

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
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.deel_contract_id) as contract_id,
    coalesce(
        c.contract_type_main, act.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.deel_contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.client_signed_at,
    act.client_signed_at,
    eor.client_sign_sow_at,
    peo.client_signed_at
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join {{ ref('dim_eor_contracts') }} as eor
on c.contract_id = eor.contract_id
full outer join {{ ref('peo_contracts') }} as peo
on c.contract_id = peo.deel_contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.client_signed_at::date, '2100-01-01'),
                 iff(c.client_signed_at between c.created_at::date
                        and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                        coalesce(act.client_signed_at, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor' or eor.contract_id is not null, coalesce(eor.client_sign_sow_at::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo' or peo.deel_contract_id is not null, coalesce(peo.client_signed_at::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.deel_contract_id) is not null)
