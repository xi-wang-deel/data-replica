{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

select
    ris.referrals_id,
    ris.inviter_profile_id,
    ps.email as inviter_email,
    ps.profile_type as inviter_type,
    ris.invitee_profile_id,
    ris.invitee_email,
    ris.invitee_first_name,
    ris.invitee_last_name,
    ris.status,
    ris.source,
    ris.reward_amount,
    ris.eligible_popup_dismissed,
    ris.gift_order_number,
    ris.status_description,
    ris.suspicious_existing_invitee,
    ris.existing_invitee_id,
    ris.gift_country,
    ris.suspicious_many_eligible,
    ris.suspicious_too_fast,
    ris.qualify_date,
    ris.claim_date,
    ris.expire_date,
    ris.invalid_date,
    ris.signup_date,
    ris.gift_issue_date,
    ris.demo_date,
    ris.notified_at,
    ris.updated_at,
    ris.created_at,
    ris.deleted_at
from
    {{ active_snapshot('referral_invitations_snapshot') }} as ris
    left join {{ active_snapshot('profile_snapshot') }} as ps
        on ris.inviter_profile_id = ps.profile_id
where ris.invitee_email not ilike '%letsdeel%'
