
{{ config(
    severity = 'warn',
    meta = {'slack_channel_id': 'C07K2U9SP2N'},
    enabled = false
) }}

-- Return all instances where End Date != Termination Date even when the latter is available

select
    contract_id,
    'dim_contracts' as source,
    termination_end_date::date as termination_end_date,
    end_date::date as end_date
from {{ ref('dim_contracts') }}
where termination_end_date is not null
and termination_end_date::date != end_date::date

union all

select
    contract_id,
    'dim_eor_contracts' as source,
    termination_end_date::date as termination_end_date,
    end_date::date as end_date
from {{ ref('dim_eor_contracts') }}
where termination_end_date is not null
and termination_end_date::date != end_date::date

union all

select
    contract_id as contract_id,
    'peo_contracts' as source,
    termination_end_date::date as termination_end_date,
    end_date::date as end_date
from {{ ref('dim_peo_contracts') }}
where termination_end_date is not null
and termination_end_date::date != end_date::date

union all

select distinct
    contract_id as contract_id,
    'int_contract_activity_daily' as source,
    date as termination_end_date,
    end_date::date as end_date
from {{ ref('int_contract_activity_daily') }}
where is_terminated = true
and end_date::date != date
