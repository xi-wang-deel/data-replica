-- int_partnership_managers

{{ config(
    schema = 'salesforce',
    materialized = "view",
    tags = ["salesforce"],
    enabled = false
) }}

with accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

opportunities as (
    select * from {{ ref('stg_salesforce_deel__opportunities') }}
),

users as (
    select *
    from {{ ref('int_salesforce_users_daily') }}
    where
        department = 'Partnerships'
        and partition_date = current_date - 1
),

account_team as (
    select distinct
        account_id,
        user_id
    from {{ ref('stg_salesforce_deel__account_team_members') }}
    where team_member_role = 'Partner Manager'
),

opportunity_team_members as (
    select *
    from {{ ref('stg_salesforce_deel__opportunity_team_members') }}
    where team_member_role = 'Partner Manager'
),

opportunity_team as (
    select
        opportunities.account_id,
        opportunity_team_members.opportunity_team_member_id,
        opportunity_team_members.opportunity_id
    from
        opportunity_team_members
        inner join opportunities
            on opportunity_team_members.opportunity_id = opportunities.opportunity_id
    qualify row_number() over (
        partition by opportunities.account_id
        order by
            opportunities.opportunity_created_at asc,
            opportunity_team_members.opportunity_team_member_created_at desc
    ) = 1
),

ref_codes as (
    select
        partner_ref_code,
        account_created_at,
        account_owner_id as ref_code_partnership_manager,
        max(partner_priority) over (partition by partner_ref_code) as ref_code_partner_priority
    from
        accounts
    where account_type = 'Partner'
    qualify row_number() over (partition by partner_ref_code order by account_created_at) = 1
),

final as (
    select
        accounts.account_id,
        coalesce(
            users.user_id,
            ref_codes.ref_code_partnership_manager
        ) as partnership_manager_id,
        coalesce(
            accounts.partner_priority,
            ref_codes.ref_code_partner_priority
        ) as partner_priority,
        opportunity_team.opportunity_id as partnership_team_opportunity_id,
        coalesce(
            opportunity_team.opportunity_team_member_id,
            users.user_id,
            ref_codes.ref_code_partnership_manager
        ) as opportunity_team_partnership_manager_id,
        account_team.user_id as account_team_partnership_manager_id,
        coalesce(
            opportunity_team_partnership_manager_id,
            partnership_manager_id
        ) as true_partner_manager_id,
        ref_codes.ref_code_partner_priority
    from
        accounts
        left join users
            on accounts.account_owner_id = users.user_id
        left join account_team
            on accounts.account_id = account_team.account_id
        left join opportunity_team
            on accounts.account_id = opportunity_team.account_id
        left join ref_codes
            on accounts.partner_ref_code = ref_codes.partner_ref_code
    where accounts.partner_ref_code is not null
    qualify row_number() over (partition by accounts.account_id order by ref_codes.account_created_at) = 1
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['account_id','partnership_manager_id', 'account_team_partnership_manager_id']) }} as unique_key
from final
