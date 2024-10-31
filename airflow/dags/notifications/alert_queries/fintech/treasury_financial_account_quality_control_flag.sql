-- treasury_financial_account_quality_control_flag

select
    case
        when
            rpt_treasury_financial_accounts.quality_issues like '%has_less_than_3_missing_balances%'
            or rpt_treasury_financial_accounts.quality_issues like '%has_balance_diff_less_than_1000%'
            then id_treasury.slack_user_id
        else id_country.slack_user_id
    end as slack_user_id,
    financial_account.financial_account_id,
    financial_account.name,
    rpt_treasury_financial_accounts.quality_issues,
    rpt_treasury_financial_accounts.currency_code,
    legal_entity.country as legal_entity_country,
    concat('https://deel.cloud.looker.com/dashboards/1905?financial+account+id=', financial_account.financial_account_id) as link_to_dashboard

from
    analytics.treasury.dim_treasury_account as financial_account
    left join analytics.rpt_treasury.rpt_treasury_financial_accounts as rpt_treasury_financial_accounts
        on financial_account.financial_account_id = rpt_treasury_financial_accounts.financial_account_id
    left join analytics.treasury.dim_treasury_deel_entity as legal_entity
        on financial_account.treasury_legal_entity_id = legal_entity.treasury_legal_entity_id
    left join analytics.data_internal.master_country_teams as mc
        on legal_entity.country = mc.country_code
    left join transformation.core.int_deel_employees as id_treasury
        on mc.treasury_owners_ = id_treasury.deel_work_email
    left join transformation.core.int_deel_employees as id_country
        on mc.cfm = id_country.deel_work_email
where
    rpt_treasury_financial_accounts.quality_control_flag = false
    and financial_account.account_status = 'Active'
    and
    (
        case
            when financial_account.financial_account_id in (1302, 3107, 8140, 2285) then false -- nium accounts
            when financial_account.account_use in ('FBO') then false
            else true
        end
    )
