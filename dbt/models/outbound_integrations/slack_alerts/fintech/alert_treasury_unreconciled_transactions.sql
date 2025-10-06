-- alert_treasury_unreconciled_transactions

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with connectivity_type_per_account as (
    select
        ft.financial_account_id,
        ft.connectivity_type,
        count(*) as count_connectivity
    from {{ ref('fact_treasury_transactions') }} as ft
    where
        ft.created_at >= dateadd(day, -365, current_timestamp())
    group by all
),

account_connectivity as (
    select
        financial_account_id,
        connectivity_type,
        sum(count_connectivity) over (partition by financial_account_id) as total_account_transactions,
        count_connectivity,
        round(count_connectivity / total_account_transactions, 3) as pct_connectivity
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
        fi.legal_name as financial_institution_name,
        ac.connectivity_type,
        legal_entity.legal_name as legal_entity_name,
        legal_entity.country as legal_entity_country,
        a.account_status,
        count(distinct t.financial_transaction_id) as count_transactions,
        count(distinct iff(r.is_reconciled = false, t.financial_transaction_id, null)) as count_unreconciled_transactions,
        round(count_unreconciled_transactions / count_transactions, 3) as pct_unreconciled,
        'U02HHDSJC2V' as slack_user_id --@Alejandra Gimenez

    from {{ ref('fact_treasury_transactions') }} as t
        left join {{ ref('fact_treasury_reconciliations') }} as r
            on t.reconciliation_id = r.reconciliation_id
        inner join {{ ref('dim_treasury_account') }} as a
            on t.financial_account_id = a.financial_account_id
        left join {{ ref('dim_treasury_deel_entity') }} as legal_entity
            on a.treasury_legal_entity_id = legal_entity.treasury_legal_entity_id
        left join {{ ref('dim_treasury_financial_institution') }} as fi
            on a.financial_institution_id = fi.financial_institution_id
        left join account_connectivity_per_account as ac
            on t.financial_account_id = ac.financial_account_id
    where
        a.account_status = 'Active'
        and t.created_at < dateadd(hour, -24, current_timestamp())
        and a.is_subledger_account = false
    group by all
    having
        count_unreconciled_transactions > 75
    order by 1
)

select * from final
