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
        b.created_date as opportunity_created_date,
        b.account_id,
        otm.team_member_name as opportunity_team_partnership_manager
    from
        {{ ref('sf_opportunity_team_member') }} as otm
        left join DEV_TRANSFORMATION.dbt_salesforce.active_salesforce_opportunities b
            on otm.opportunity_id = b.opportunity_id
    where
        team_member_role = 'Partner Manager'
        and is_deleted = false
        and team_member_name is not null
    qualify row_number() over (partition by account_id order by b.created_date asc) = 1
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
)

select distinct
        asa.account_id,
        asa.account_name,
        asa.partner_ref_code,
        asa.partner_channel,
        asa.partner_type,
        asu.user_name as partnerships_manager,
        ot.opportunity_id as partnership_team_opportunity_id,
        ot.opportunity_team_partnership_manager,
        at.account_team_partnership_manager
    from
        {{ ref('active_salesforce_accounts') }} as asa
        left join {{ ref('active_salesforce_users') }} as asu
            on asa.owner_id = asu.user_id
        left join opportunity_team as ot
            on ot.account_id = asa.account_id
        left join account_team as at
            on at.account_id = asa.account_id
    where
        asa.account_type = 'Partner'
        and asa.partner_ref_code is not null
        and asu.department = 'Partnerships'
        and asu.is_active = true
        qualify row_number() over (partition by asa.partner_ref_code order by asa.created_date desc) = 1
