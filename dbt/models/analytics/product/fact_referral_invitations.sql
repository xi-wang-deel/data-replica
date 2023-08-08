-- fact_referral_invitations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with referral_invitations as (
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
        {{ ref('stg_deel_public__referral_invitations') }} as ris
        left join {{ ref('stg_deel_public__profile') }} as ps
            on ris.inviter_profile_id = ps.profile_id
    where ris.invitee_email not ilike '%letsdeel%'
),

clients_with_1_contract_1 as (
    select distinct fri.invitee_profile_id
    from {{ ref('stg_deel_public__referral_invitations') }} fri
    where
        fri.status != 'INVALID'
        and fri.invitee_profile_id is not null
        and fri.invitee_email not ilike '%letsdeel%'
),

clients_with_1_contract_2 as (
    select
        fc.client_profile_id,
        count(*) as total_contractors
    from
        clients_with_1_contract_1 r
        left join {{ ref('fact_contracts') }} fc
            on r.invitee_profile_id = fc.client_profile_id
    group by 1
    having total_contractors = 1
),

paid_rewards as (     -- referrals 2.0 logic
    select
        referral_invitation_id,
        count(*) as paid_rewards
    from {{ ref('stg_deel_public__referral_invitation_rewards') }}
    where reward_status = 'PAID'
    group by 1
),

pending_rewards as (     -- referrals 2.0 logic
    select
        referral_invitation_id,
        count(*) as pending_rewards
    from {{ ref('stg_deel_public__referral_invitation_rewards') }}
    where reward_status = 'PENDING'
    group by 1
),

total_rewards as (      -- referrals 2.0 logic
    select
        referral_invitation_id,
        count(*) as total_rewards
    from {{ ref('stg_deel_public__referral_invitation_rewards') }}
    group by 1
),

final as (
    select
        ri.referrals_id,
        ri.inviter_profile_id,
        ri.inviter_email,
        ri.inviter_type,
        ri.invitee_profile_id,
        ri.invitee_email,
        ri.invitee_first_name,
        ri.invitee_last_name,
        ri.status,
        ri.source,
        ri.reward_amount,
        ri.eligible_popup_dismissed,
        ri.gift_order_number,
        ri.status_description,
        ri.suspicious_existing_invitee,
        ri.existing_invitee_id,
        ri.gift_country,
        ri.suspicious_many_eligible,
        ri.suspicious_too_fast,
        ri.qualify_date,
        ri.claim_date,
        ri.expire_date,
        ri.invalid_date,
        ri.signup_date,
        ri.gift_issue_date,
        ri.demo_date,
        pr.paid_rewards,
        per.pending_rewards,
        tr.total_rewards,
        case when tr.total_rewards is not null then 'yes' end as referral_2_has_reward,
        ri.notified_at,
        ri.updated_at,
        ri.created_at,
        ri.deleted_at,
        cc.total_contractors as clients_with_1_contract
    from referral_invitations ri
        left join clients_with_1_contract_2 cc on cc.client_profile_id = ri.invitee_profile_id
        left join paid_rewards pr on pr.referral_invitation_id = ri.referrals_id
        left join pending_rewards per on per.referral_invitation_id = ri.referrals_id
        left join total_rewards tr on tr.referral_invitation_id = ri.referrals_id
)

select *
from final
