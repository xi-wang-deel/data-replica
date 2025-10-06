-- stg_deel_public__referral_invitations.sql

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
        id as referral_invitation_id,
        profile_id as inviter_profile_id,
        invitee_profile_id,
        existing_invitee_id,

        -- Strings
        invitee_email,
        invitee_first_name,
        invitee_last_name,
        concat_ws(' ', invitee_first_name, invitee_last_name) as invitee_full_name,
        lower(status) as referral_status,
        {{ nullify('status_description') }} as referral_status_description,
        lower(source) as referral_source,
        gift_order_number as gift_card_code,
        gift_country as gift_country_code,
        'https://admin.deel.network/growth/referrals/' || referral_invitation_id as admin_link,

        -- Numerics
        try_to_number(reward_amount::varchar) as total_reward_amount,
        try_to_number(earned_amount::varchar) as total_earned_amount,

        -- Booleans
        (suspicious_existing_invitee = true or suspicious_many_eligible = true or suspicious_too_fast = true) as is_suspicious,
        suspicious_existing_invitee as is_suspicious_existing_invitee,
        suspicious_many_eligible as is_suspicious_many_eligible,
        suspicious_too_fast as is_suspicious_too_fast,
        eligible_popup_dismissed as is_eligible_popup_dismissed,

        -- Date & Timestamps
        qualify_date::date as qualify_date,
        claim_date::date as claim_date,
        expire_date::date as expire_date,
        invalid_date::date as invalid_date,
        signup_date::date as signup_date,
        gift_issue_date::date as gift_issue_date,
        demo_date::date as demo_date,
        notified_at::timestamp_tz as notified_at,
        last_notified_at::timestamp_tz as last_notified_at,
        created_at::timestamp_tz as referral_created_at,
        updated_at::timestamp_tz as referral_updated_at

    from {{ source('deel_public_stream', 'referral_invitations') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
        and {{ filter_out_test_profile_id('profile_id') }}
        and invitee_email not like '%deel.wtf%' -- remove test invites
)

select *
from final
