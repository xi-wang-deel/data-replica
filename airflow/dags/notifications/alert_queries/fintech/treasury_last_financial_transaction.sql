-- treasury_last_financial_transaction

select
    t.financial_account_id,
    a.name as financial_account_name,
    financial_institution.legal_name as financial_institution_name,
    legal_entity.legal_name as legal_entity_name,
    legal_entity.country as legal_entity_country,
    a.account_status,
    max(t.created_at) as last_created_transaction,
    datediff(
        hour,
        max(convert_timezone('UTC', t.created_at)),
        convert_timezone('UTC', current_timestamp())
    ) AS hours_since_last_tx,
    'D0609HCTDKJ' as slack_user_id --@Alejandra Gimenez

from analytics.treasury.fact_treasury_transactions as t
    inner join analytics.treasury.dim_treasury_account as a
        on t.financial_account_id = a.financial_account_id
    left join analytics.treasury.dim_treasury_deel_entity as legal_entity
        on a.treasury_legal_entity_id = legal_entity.treasury_legal_entity_id
    left join analytics.treasury.dim_treasury_financial_institution as financial_institution
        on a.financial_institution_id = financial_institution.financial_institution_id
where
    a.account_status = 'Active'
    and a.is_subledger_account = false
group by all
having
    hours_since_last_tx > 48
    and last_created_transaction >= '2024-01-01'
order by 1 asc