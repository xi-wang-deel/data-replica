
{{ config(
    severity = 'warn',
    meta = {'slack_channel_id': 'C07K2U9SP2N'},
    enabled = false
) }}

-- Return all contracts that are missing in one or more of the main Analytical Contracts tables

select
    coalesce(c.contract_id, eor.contract_id, peo.contract_id) as contract_id,
    coalesce(
        c.contract_type_main,
        case when eor.contract_id is not null then 'eor' end,
        case when peo.contract_id is not null then 'peo' end
    ) as contract_type_main,
    c.contract_id is not null as is_in_dim_contracts,
    eor.contract_id is not null as is_in_dim_eor_contracts,
    peo.contract_id is not null as is_in_peo_contracts
from {{ ref('dim_contracts') }} as c
full outer join {{ ref('dim_eor_contracts') }} as eor
on c.contract_id = eor.contract_id
full outer join {{ ref('dim_peo_contracts') }} as peo
on c.contract_id = peo.contract_id
full outer join {{ ref('contract_parity_known_exceptions') }} as k
on c.contract_id = k.contract_id
where k.contract_id is null -- Remove all known exceptions
and (
    c.contract_id is null
    or (c.contract_type_main = 'eor' and eor.contract_id is null)
    or (c.contract_type_main = 'peo' and peo.contract_id is null)
)