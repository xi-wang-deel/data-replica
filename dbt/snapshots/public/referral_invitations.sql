{% snapshot referral_invitations_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'referrals_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    id as referrals_id,
    profile_id as inviter_profile_id,
    invitee_profile_id,
    invitee_email,
    invitee_first_name,
    invitee_last_name,
    status,
    source,

    reward_amount,
    eligible_popup_dismissed,
    gift_order_number,
    status_description,
    suspicious_existing_invitee,
    existing_invitee_id,
    gift_country,
    suspicious_many_eligible,
    suspicious_too_fast,

    qualify_date,
    claim_date,
    expire_date,
    invalid_date,
    signup_date,
    gift_issue_date,
    demo_date,

    notified_at,
    updated_at,
    created_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced

from {{ source('deel_public', 'referral_invitations') }}

{% endsnapshot %}
