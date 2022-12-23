{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['salesforce']
) }}

with first_partnership_manager as (
    select
    a.account_id,
    b.opportunity_id,
    atm.team_member_name as account_partnership_manager,
    b.created_date,
    rank() over(partition by a.account_id order by b.created_date) as rnk
from
    {{ ref('active_salesforce_accounts')}} a
    left join {{ ref('active_salesforce_opportunities')}} b
        on a.account_id = b.account_id
    left join {{ ref('sf_account_team_member') }} as atm
        on a.account_id = atm.account_id
        and atm.team_member_role = 'Partner Manager'
        and atm.is_deleted = false
    where atm.team_member_name is not null
)

select distinct
    asa.account_name,
    asa.partner_ref_code,
    asa.partner_channel,
    asa.partner_type,
    asu.user_name as partnerships_manager,
    fpm.account_partnership_manager as first_partnership_manager
from
    {{ ref('active_salesforce_accounts') }} as asa
    left join {{ ref('active_salesforce_users') }} as asu
        on asa.owner_id = asu.user_id
    left join first_partnership_manager as fpm
        on fpm.account_id = asa.account_id
        and rnk = 1
--where asa.account_type = 'Partner'
  --  and asa.partner_ref_code is not null
    --and asu.department = 'Partnerships'
    --and asu.is_active = true
qualify row_number() over (partition by asa.partner_ref_code order by asa.created_date desc) = 1
