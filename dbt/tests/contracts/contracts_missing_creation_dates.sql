
{{ config(
    severity = 'warn',
    meta = {'slack_channel_id': 'C07K2U9SP2N'},
    enabled = false
) }}

-- Return all instances where the Contract Creation date is missing

select
    contract_id,
    'dim_contracts' as source
from {{ ref('dim_contracts') }}
where created_at is null

union all

select
    contract_id,
    'dim_eor_contracts' as source
from {{ ref('dim_eor_contracts') }}
where created_at is null

union all

select
    contract_id as contract_id,
    'peo_contracts' as source
from {{ ref('dim_peo_contracts') }}
where created_at is null

union all

select distinct
    contract_id as contract_id,
    'int_contract_activity_daily' as source
from {{ ref('int_contract_activity_daily') }}
where created_at is null
