-- stg_deel_public__country_employer_work_items.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as item_id,
        countryemployercheckid as country_employer_check_id,
        employeecontractid as employee_contract_id,
        description,
        status,
        createdat as created_at,
        deletedat as deleted_at,
        executedat as executed_at,
        updatedat as updated_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'countryemployerworkitems') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
