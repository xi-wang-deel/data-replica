-- stg_deel_public__referral_invitation_rewards.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        -- IDs
        id as referral_reward_id,
        referral_invitation_id,
        contract_id,

        -- Strings
        country as reward_country_code,
        code as gift_card_code,
        lower(type) as profile_type,
        lower(status) as reward_status,

        -- Numerics
        try_to_number(reward_amount::varchar) as reward_amount,

        -- Timestamps
        issue_date::timestamp_tz as reward_issued_at,
        created_at::timestamp_tz as reward_created_at,
        updated_at::timestamp_tz as reward_updated_at
    from {{ source('deel_public_stream', 'referral_invitation_rewards') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
        and {{ filter_out_test_contract_id('contract_id') }}
)

select *
from final
