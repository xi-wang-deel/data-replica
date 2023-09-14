{% snapshot country_employer_work_items_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'item_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as item_id,
    createdat as created_at,
    deletedat as deleted_at,
    executedat as executed_at,
    countryemployercheckid as country_employer_check_id,
    description,
    employeecontractid as employee_contract_id,
    status,
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'countryemployerworkitems') }}

{% endsnapshot %}
