-- stg_deel_public__guarantees.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as guarantees_id,
        contractid as contract_id,
        policyid as policy_id,
        answers as answers,
        eligible as eligible,
        plan as plan,
        assessment as assessment,
        plannoticeperiod as plan_notice_period,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_synced,
        _fivetran_deleted
    from {{ source('deel_public','guarantees') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
