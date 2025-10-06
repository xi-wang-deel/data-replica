-- alert_treasury_financial_account_quality_control_flag

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with alert as (
    select
        case
            when
                rtfa.quality_issues like '%has_less_than_3_missing_balances%'
                or rtfa.quality_issues like '%has_balance_diff_less_than_1000%'
                then id_treasury.slack_user_id
            else id_country.slack_user_id
        end as slack_user_id,
        financial_account.financial_account_id,
        financial_account.name,
        rtfa.quality_issues,
        rtfa.currency_code,
        legal_entity.country as legal_entity_country,
        concat('https://deel.cloud.looker.com/dashboards/1905?financial+account+id=', financial_account.financial_account_id) as link_to_dashboard

    from
        {{ ref('dim_treasury_account') }} as financial_account
        left join {{ ref('rpt_treasury_financial_accounts') }} as rtfa
            on financial_account.financial_account_id = rtfa.financial_account_id
        left join {{ ref('dim_treasury_deel_entity') }} as legal_entity
            on financial_account.treasury_legal_entity_id = legal_entity.treasury_legal_entity_id
        left join {{ ref('master_country_teams') }} as mc
            on legal_entity.country = mc.country_code
        left join {{ ref('int_deel_employees') }} as id_treasury
            on mc.treasury_owners_ = id_treasury.deel_work_email
        left join {{ ref('int_deel_employees') }} as id_country
            on mc.cfm = id_country.deel_work_email
    where
        rtfa.quality_control_flag = false
        and financial_account.account_status = 'Active'
        and
        (
            case
                when financial_account.financial_account_id in (1302, 3107, 8140, 2285) then false -- nium accounts
                when financial_account.account_use in ('FBO') then false
                else true
            end
        )

)

select *
from alert
