-- treasury_last_financial_transaction

with connectivity_type_per_account as (
    select
        ft.financial_account_Id,
        ft.connectivity_type,
        count(1) as count_connectivity,
    from analytics.treasury.fact_treasury_transactions as ft
    where
        ft.created_at >= DATEADD(day, -365, CURRENT_TIMESTAMP())
    group by all
),

account_connectivity as (
    select
        financial_account_id,
        connectivity_type,
        sum(count_connectivity) over (partition by financial_account_id) as total_account_transactions,
        count_connectivity,
        round(count_connectivity / total_account_transactions,3) as pct_connectivity
    from connectivity_type_per_account
    qualify
        pct_connectivity > 0.3
),

account_connectivity_per_account as (
    select
        financial_account_id,
        array_to_string(array_agg(connectivity_type), ', ') as connectivity_type
    from account_connectivity
    group by all
),

final as (
    select
        t.financial_account_id,
        a.name as financial_account_name,
        financial_institution.legal_name as financial_institution_name,
        ac.connectivity_type,
        legal_entity.legal_name as legal_entity_name,
        legal_entity.country as legal_entity_country,
        a.account_status,
        max(t.created_at) as last_created_transaction,
        datediff(
            hour,
            max(convert_timezone('UTC', t.created_at)),
            convert_timezone('UTC', current_timestamp())
        ) AS hours_since_last_tx,
        'U02HHDSJC2V' as slack_user_id --@Alejandra Gimenez

    from analytics.treasury.fact_treasury_transactions as t
        inner join analytics.treasury.dim_treasury_account as a
            on t.financial_account_id = a.financial_account_id
        left join analytics.treasury.dim_treasury_deel_entity as legal_entity
            on a.treasury_legal_entity_id = legal_entity.treasury_legal_entity_id
        left join analytics.treasury.dim_treasury_financial_institution as financial_institution
            on a.financial_institution_id = financial_institution.financial_institution_id
        left join account_connectivity_per_account as ac
            on t.financial_account_id = ac.financial_account_id
    where
        a.account_status = 'Active'
        and a.is_subledger_account = false
        and (a.account_type not in ('Investments') or a.account_type is null)
    group by all
    having
        hours_since_last_tx > 120
        and last_created_transaction >= '2024-01-01'
    order by 1 asc
)

select * from final