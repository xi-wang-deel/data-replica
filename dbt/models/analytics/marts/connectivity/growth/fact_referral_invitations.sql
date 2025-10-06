-- fact_referral_invitations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product_growth',
    tags = ['bi_daily']
) }}

with referrals as (

    select
        invites.*,
        profiles.name as inviter_full_name,
        lower(profiles.email) as inviter_email,
        profiles.profile_type as inviter_profile_type,
        profiles.profile_category as inviter_profile_category,
        countries.name as gift_country_name

    from {{ ref('stg_deel_public__referral_invitations') }} as invites
        inner join {{ ref('stg_deel_public__profile') }} as profiles
            on invites.inviter_profile_id = profiles.profile_id
        left join {{ ref('dim_country') }} as countries
            on invites.gift_country_code = countries.alpha_2

),

rewards as (

    select
        referral_invitation_id,
        count(*) as reward_count,
        count(case when reward_status = 'paid' then 1 end) as paid_reward_count,
        count(case when reward_status = 'pending' then 1 end) as pending_reward_count,
        sum(reward_amount) as total_rewards_amount,
        sum(case when reward_status = 'paid' then reward_amount else 0 end) as total_paid_rewards_amount,
        sum(case when reward_status = 'pending' then reward_amount else 0 end) as total_pending_rewards_amount
    from {{ ref('stg_deel_public__referral_invitation_rewards') }}
    group by 1

),

final as (

    select
        referrals.referral_invitation_id,
        referrals.inviter_profile_id,
        referrals.invitee_profile_id,
        referrals.existing_invitee_id,

        referrals.inviter_full_name,
        referrals.inviter_email,
        referrals.inviter_profile_type,
        referrals.inviter_profile_category,
        referrals.invitee_full_name,
        referrals.invitee_email,
        referrals.referral_status,
        referrals.referral_status_description,
        referrals.referral_source,
        referrals.gift_card_code,
        referrals.gift_country_code,
        referrals.gift_country_name,
        referrals.admin_link,

        coalesce(rewards.reward_count, 0) as reward_count,
        coalesce(rewards.paid_reward_count, 0) as paid_reward_count,
        coalesce(rewards.pending_reward_count, 0) as pending_reward_count,
        coalesce(rewards.total_rewards_amount, 0) as total_rewards_amount,
        coalesce(rewards.total_paid_rewards_amount, 0) as total_paid_rewards_amount,
        coalesce(rewards.total_pending_rewards_amount, 0) as total_pending_rewards_amount,

        referrals.is_suspicious,
        referrals.is_suspicious_existing_invitee,
        referrals.is_suspicious_many_eligible,
        referrals.is_suspicious_too_fast,
        referrals.is_eligible_popup_dismissed,

        referrals.qualify_date,
        referrals.claim_date,
        referrals.expire_date,
        referrals.invalid_date,
        referrals.signup_date,
        referrals.gift_issue_date,
        referrals.demo_date,
        referrals.notified_at,
        referrals.last_notified_at,
        referrals.referral_created_at,
        referrals.referral_updated_at

    from referrals
        left join rewards on referrals.referral_invitation_id = rewards.referral_invitation_id

)

select *
from final
