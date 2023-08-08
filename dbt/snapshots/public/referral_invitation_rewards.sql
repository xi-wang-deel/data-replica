{% snapshot referral_invitation_rewards_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'referral_reward_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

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

{% endsnapshot %}
