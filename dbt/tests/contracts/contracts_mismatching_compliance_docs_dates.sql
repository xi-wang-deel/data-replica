
{{ config(
    severity = 'warn',
    meta = {'slack_channel_id': 'C07K2U9SP2N'},
    enabled = false
) }}

-- Return all instances where the Contract Compliance Docs Submission Date is different across multiple tables for a single contract
-- This is not intended and should be treated as a data error.

with contracts_activity_dates as (

    select
        date as compliance_docs_submitted_date,
        contract_id,
        contract_type_main
    from {{ ref('int_contract_activity_daily') }}
    where is_compliance_docs_completed_on_date = true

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
    coalesce(c.contract_id, act.contract_id, eor.contract_id, peo.contract_id) as contract_id,
    coalesce(
        c.contract_type_main, act.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.compliance_docs_submitted_date,
    act.compliance_docs_submitted_date,
    eor.compliance_docs_submitted_date,
    peo.compliance_docs_submitted_date
from contracts_filtered as c
full outer join contracts_activity_dates as act
on c.contract_id = act.contract_id
full outer join {{ ref('dim_eor_contracts') }} as eor
on c.contract_id = eor.contract_id
full outer join {{ ref('dim_peo_contracts') }} as peo
on c.contract_id = peo.contract_id
where array_size(
        array_compact(
            array_distinct(
                [
                 coalesce(c.compliance_docs_submitted_date::date, '2100-01-01'),
                 iff(c.compliance_docs_submitted_date between c.created_at::date
                    and least_ignore_nulls(c.termination_end_date, c.deactivated_at, current_date),
                    coalesce(act.compliance_docs_submitted_date::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'eor' or eor.contract_id is not null, coalesce(eor.compliance_docs_submitted_date::date, '2100-01-01'), null),
                 iff(c.contract_type_main = 'peo' or peo.contract_id is not null, coalesce(peo.compliance_docs_submitted_date::date, '2100-01-01'), null)
                 ]
            )
        )
) > 1
and (c.contract_type_main is not null
or coalesce(act.contract_id, eor.contract_id, peo.contract_id) is not null)
