
{{ config(
    severity = 'warn',
    enabled = False
) }}

-- Return all instances where the Client Signature date is different across multiple tables for a single contract
-- This is not intended and should be treated as a data error.

with contracts_activity_dates as (

    select
        date as client_signed_at,
        contract_id
    from {{ ref('int_all_contracts_activity') }}
    where is_client_signature_completed_on_date = true

)

select
    c.contract_id,
    c.client_signed_at,
    act.client_signed_at,
    eor.client_sign_sow_at,
    peo.client_signed_at
from {{ ref('dim_contracts') }} as c
left join contracts_activity_dates as act
on c.contract_id = act.contract_id
left join {{ ref('dim_eor_contracts') }} as eor
on c.contract_id = eor.contract_id
left join {{ ref('peo_contracts') }} as peo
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