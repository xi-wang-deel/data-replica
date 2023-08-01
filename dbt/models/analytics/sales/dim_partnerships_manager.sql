{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['salesforce']
) }}

with opportunity_team as (
    select
        otm.opportunity_id,
        op.created_date as opportunity_created_date,
        op.account_id,
        otm.team_member_name as op_team_partnership_manager,
        otm.created_date as opportunity_team_created_date
    from
        {{ ref('sf_opportunity_team_member') }} as otm
        left join {{ ref('active_salesforce_opportunities') }} op
            on otm.opportunity_id = op.opportunity_id
    where
        otm.team_member_role = 'Partner Manager'
        and otm.is_deleted = false
        and otm.team_member_name is not null
    qualify row_number() over (partition by op.account_id order by op.created_date asc, opportunity_team_created_date desc) = 1
),

account_team as (
    select
        account_id,
        team_member_name as account_team_partnership_manager
    from
        {{ ref('sf_account_team_member') }}
    where
        team_member_role = 'Partner Manager'
        and is_deleted = false
        and team_member_name is not null
),

users as (
    select
        user_id,
        user_name as partner_manager
    from {{ ref('active_salesforce_users') }}
    where
        department = 'Partnerships'
        and is_active = true
),

ref_code_partnership_manager as (
    select
        lower(asa.partner_ref_code) as partner_ref_code,
        max(u.partner_manager) as ref_code_partnership_manager,
        max(asa.partner_priority) as ref_code_partner_priority
    from
        {{ ref('active_salesforce_accounts') }} as asa
        left join users as u
            on asa.owner_id = u.user_id
    where asa.account_type = 'Partner'
    group by 1
)

    select distinct
        asa.account_id,
        asa.account_name,
        lower(asa.partner_ref_code) as partner_ref_code,
        asa.partner_channel,
        asa.partner_type,
        asa.account_type,
        asa.account_record_type,
        coalesce(u.partner_manager,rcpm.ref_code_partnership_manager) as partnership_manager,
        coalesce(asa.partner_priority, rcpm.ref_code_partner_priority) as partner_priority,
        ot.opportunity_id as partnership_team_opportunity_id,
        coalesce(ot.op_team_partnership_manager,
            u.partner_manager,
            rcpm.ref_code_partnership_manager) as opportunity_team_partnership_manager,
        at.account_team_partnership_manager,
        coalesce(opportunity_team_partnership_manager, partnership_manager) as true_partner_manager
    from
        {{ ref('active_salesforce_accounts') }} as asa
        left join users as u
            on asa.owner_id = u.user_id
        left join opportunity_team as ot
            on ot.account_id = asa.account_id
        left join account_team as at
            on at.account_id = asa.account_id
        left join ref_code_partnership_manager as rcpm
            on lower(asa.partner_ref_code) = rcpm.partner_ref_code
    qualify row_number() over (partition by asa.account_id order by asa.created_date desc) = 1
