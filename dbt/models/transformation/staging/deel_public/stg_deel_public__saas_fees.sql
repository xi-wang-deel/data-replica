-- stg_deel_public__saas_fees.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as saasfees_id,
        contractid as contract_id,
        teamid as team_id,
        organizationid as organization_id,
        profileid as profile_id,
        type,
        amount,
        reasonfortrial as reason_for_trial,
        trialend as trial_end_at,

        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'saasfees') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
