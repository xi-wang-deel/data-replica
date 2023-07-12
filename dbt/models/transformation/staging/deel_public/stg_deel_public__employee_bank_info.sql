-- stg_deel_public__employee_bank_info.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as employee_bank_info_id,
        employeeid as employee_profile_id,
        payload,
        status,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'employeebankinfo') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
