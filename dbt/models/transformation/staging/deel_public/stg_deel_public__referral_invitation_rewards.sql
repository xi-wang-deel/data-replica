-- stg_deel_public__referral_invitation_rewards.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as referral_reward_id,
        country,
        reward_amount,
        code as gift_card_code,
        referral_invitation_id,
        contract_id,
        type as profile_type,
        status as reward_status,
        issue_date,
        created_at,
        deleted_at,
        updated_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'referral_invitation_rewards') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
