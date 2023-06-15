{{
  config(
    materialized = 'table',
    database = env_var ('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'business_control',
    tags = ['hourly', 'business_control'],
) }}

with
-- Invoices
    dim_organization as (
        select
            organization_id,
            account_name,
            legal_company_name_clean,
            netx_type
        from
            {{ ref('dim_organization') }}
        where
            total_contracts_ever > 0 or account_id is not null
),

reactivated_invoices as (
    select
        -- contract
        child_invoices.contract_id as contract_id,

        -- client & organization
        client.email as client_email,
        organization.account_name as organization_account_name,

        -- parent invoice
        (to_char(to_date(parent_invoices.created_at), 'yyyy-mm-dd')) as parent_invoices_created_date,
        parent_invoices.invoice_id as parent_invoices_invoice_id,
        parent_invoices.automation_rule_id as parent_invoices_automation_rule_id,
        (to_char(to_date(parent_invoices.paid_at), 'yyyy-mm-dd')) as parent_invoices_paid_date,
        parent_invoices.reactivated_invoice_id as parent_invoices_reactivated_invoice_id,
        parent_invoices.status as parent_invoices_status,

        -- child invoice
        child_invoices.invoice_id as child_invoices_invoice_id,
        child_contractor.name as child_contractor_name,
        child_contractor.is_contractor_blocked as is_contractor_blocked,
        (case when child_invoices.is_paid_to_contractor then 'yes' else 'no' end) as child_invoices_is_paid_to_contractor,
        child_invoices.reactivated_invoice_id as child_invoices_reactivated_invoice_id,
        child_invoices.status as child_invoices_status,
        child_invoices.currency as child_invoices_currency,
        child_invoices.amount as child_invoices_amount,
        child_invoices.amount_usd as child_invoices_amount_usd,
        child_invoices.contractor_profile_id as child_invoices_contractor_profile_id,

        -- others
        automation_rules.name as automation_rules_name,
        iff(fact_contracts.organization_id in ('3536', '72564', '5650', '3940', '17757', '39203'), true, false) as is_internal_deel_contractor,
        fact_contracts.contract_type_group

    from
        {{ ref('fact_invoices') }} as child_invoices
        full outer join {{ ref('fact_invoices') }} as parent_invoices
           on (child_invoices.parent_invoice_id) = (parent_invoices.invoice_id)
        left join {{ ref('dim_team') }} as team
           on (child_invoices.team_id) = (team.team_id)
        left join dim_organization as organization
           on (team.organization_id) = (organization.organization_id)
        left join {{ ref('dim_profile') }} as client
           on (parent_invoices.client_profile_id) = (client.profile_id)
        left join {{ ref('dim_profile') }} as child_contractor
           on (child_invoices.transformed_contractor_profile_id) = (child_contractor.profile_id)
        left join {{ ref('dim_automation_rule') }} as automation_rules
           on (parent_invoices.automation_rule_id) = (automation_rules.automation_rule_id)
        left join {{ ref('fact_contracts') }} as fact_contracts
            on child_invoices.contract_id = fact_contracts.contract_id
    where
       (child_invoices.is_paid_to_contractor)
       and (parent_invoices.payment_method) != 'internal'
       and (parent_invoices.status) = 'failed'
       and ((child_invoices.is_parent_invoice) = false
            and (parent_invoices.is_parent_invoice) = true)
),

-- Deposit data
child_invoices as (
    select
        invoice_id,
        amount_usd,
        amount,
        status,
        reactivated_invoice_id
    from
        {{ ref('fact_invoices') }}
),

fact_contracts as (
    select
        contract_id,
        organization_id
    from
        {{ ref('fact_contracts') }}
),

dim_organization_contract as (
--     cte to have a organization_id <> contract_id table
    select
        dim_organization.organization_id,
        dim_organization.legal_company_name_clean,
        dim_organization.netx_type,
        fact_contracts.contract_id
    from
        dim_organization
        left join fact_contracts
            on dim_organization.organization_id = fact_contracts.organization_id
    where
        fact_contracts.contract_id is not null
),

master_eor_deposits as (
    select
        eor_contract_id,
        contract_id,
        currency,
        standard_deposit_amount_usd,
        shield_deposit_amount_usd,
        total_deposit_net_position_amount_usd
    from
        {{ ref('master_eor_deposits') }}
),

total_deposits_per_organization as (
    select
        dim_organization_contract.organization_id,
        sum(master_eor_deposits.standard_deposit_amount_usd) as standard_deposit_amount_usd,
        sum(master_eor_deposits.shield_deposit_amount_usd) as shield_deposit_amount_usd,
        sum(master_eor_deposits.total_deposit_net_position_amount_usd) as total_deposit_net_position_amount_usd
    from
        dim_organization_contract
        left join master_eor_deposits
            on dim_organization_contract.contract_id = master_eor_deposits.contract_id
    group by
        dim_organization_contract.organization_id
),

-- Contract balance
balances as (
    select
        t.profile_id,
        t.contract_id,
        date_trunc('day', t.created_at) as created_at,
        t.transaction_currency,
        t.transaction_type,
        iff(t.transaction_type = 'pay_out', t.amount_local_currency * -1, t.amount_local_currency) as amount_local_currency
    from
        {{ ref('fact_transactions') }} as t
    where
        t.profile_id >= 0
),

last_transaction_currency as (
    select
        fact_transactions.transaction_currency,
        min(fact_transactions.created_at) as min_created_at
    from
        {{ ref('fact_transactions') }} as fact_transactions
    where
        transaction_type = 'pay_out'
    group by
        fact_transactions.transaction_currency
),

fx_rate_dec as (
    select
        fact_transactions.transaction_currency,
        avg(fact_transactions.currency_fx_rate) as currency_fx_rate
    from
        {{ ref('fact_transactions') }} as fact_transactions
        inner join last_transaction_currency
            on last_transaction_currency.min_created_at = fact_transactions.created_at
            and last_transaction_currency.transaction_currency = fact_transactions.transaction_currency
            and fact_transactions.transaction_type = 'pay_out'
    group by
        fact_transactions.transaction_currency
),

balances_agg as (
    select
        profile_id,
        transaction_currency,
        sum(amount_local_currency) as net_position,
        sum(iff(transaction_type = 'pay_out', amount_local_currency,0)) as sum_pay_out,
        sum(iff(transaction_type = 'pay_in', amount_local_currency,0)) as sum_pay_in
    from
        balances
    group by
        profile_id,
        transaction_currency
    order by net_position desc
),

balances_agg_usd as (
    select
        balances_agg.profile_id,
        sum(balances_agg.net_position / fx_rate_dec.currency_fx_rate) as net_position_usd,
        sum(balances_agg.sum_pay_out / fx_rate_dec.currency_fx_rate) as sum_pay_out_usd,
        sum(balances_agg.sum_pay_in / fx_rate_dec.currency_fx_rate) as sum_pay_in_usd

    from
        balances_agg
        left join fx_rate_dec
            on balances_agg.transaction_currency = fx_rate_dec.transaction_currency
    group by
        balances_agg.profile_id
)

--------- ####### Final query ########
select
    balances_agg_usd.profile_id,
    balances_agg_usd.net_position_usd,
    balances_agg_usd.sum_pay_in_usd,
    balances_agg_usd.sum_pay_out_usd,

    -- reactivated_invoices
    reactivated_invoices.contract_id,

    -- client & organization
    reactivated_invoices.client_email,
    reactivated_invoices.organization_account_name,

    -- parent invoice
    reactivated_invoices.parent_invoices_created_date,
    reactivated_invoices.parent_invoices_invoice_id,
    reactivated_invoices.parent_invoices_automation_rule_id,
    reactivated_invoices.parent_invoices_paid_date,
    reactivated_invoices.parent_invoices_reactivated_invoice_id,
    reactivated_invoices.parent_invoices_status,

    -- child invoice
    reactivated_invoices.child_invoices_invoice_id,
    reactivated_invoices.child_contractor_name,
    reactivated_invoices.is_contractor_blocked,
    reactivated_invoices.child_invoices_is_paid_to_contractor,
    reactivated_invoices.child_invoices_status,
    reactivated_invoices.child_invoices_currency,
    reactivated_invoices.child_invoices_amount,
    reactivated_invoices.child_invoices_amount_usd,
    reactivated_invoices.child_invoices_contractor_profile_id,
    reactivated_invoices.automation_rules_name,
    reactivated_invoices.contract_type_group,
    reactivated_invoices.is_internal_deel_contractor,

    iff(reactivated_child_invoices_l5.invoice_id is null,0, 1) +
        iff(reactivated_child_invoices_l4.invoice_id is null,0, 1) +
        iff(reactivated_child_invoices_l3.invoice_id is null,0, 1) +
        iff(reactivated_child_invoices_l2.invoice_id is null,0, 1) +
        iff(reactivated_child_invoices_l1.invoice_id is null,0, 1) as invoice_iteration_count,

    reactivated_child_invoices_l1.invoice_id as reactivated_invoice_id_l1,
    reactivated_child_invoices_l1.amount_usd as reactivated_amount_usd_l1,
    reactivated_child_invoices_l1.status as reactivated_status_l1,

    reactivated_child_invoices_l2.invoice_id as reactivated_invoice_id_l2,
    reactivated_child_invoices_l2.amount_usd as reactivated_amount_usd_l2,
    reactivated_child_invoices_l2.status as reactivated_status_l2,

    reactivated_child_invoices_l3.invoice_id as reactivated_invoice_id_l3,
    reactivated_child_invoices_l3.amount_usd as reactivated_amount_usd_l3,
    reactivated_child_invoices_l3.status as reactivated_status_l3,

    reactivated_child_invoices_l4.invoice_id as reactivated_invoice_id_l4,
    reactivated_child_invoices_l4.amount_usd as reactivated_amount_usd_l4,
    reactivated_child_invoices_l4.status as reactivated_status_l4,

    reactivated_child_invoices_l5.invoice_id as reactivated_invoice_id_l5,
    reactivated_child_invoices_l5.amount_usd as reactivated_amount_usd_l5,
    reactivated_child_invoices_l5.status as reactivated_status_l5,
    coalesce(reactivated_child_invoices_l5.amount,
                reactivated_child_invoices_l4.amount,
                reactivated_child_invoices_l3.amount,
                reactivated_child_invoices_l2.amount,
                reactivated_child_invoices_l1.amount,
                reactivated_invoices.child_invoices_amount) as final_amount,
    coalesce(reactivated_child_invoices_l5.amount_usd,
                reactivated_child_invoices_l4.amount_usd,
                reactivated_child_invoices_l3.amount_usd,
                reactivated_child_invoices_l2.amount_usd,
                reactivated_child_invoices_l1.amount_usd,
                reactivated_invoices.child_invoices_amount_usd) as final_amount_usd,
    coalesce(reactivated_child_invoices_l5.invoice_id,
                reactivated_child_invoices_l4.invoice_id,
                reactivated_child_invoices_l3.invoice_id,
                reactivated_child_invoices_l2.invoice_id,
                reactivated_child_invoices_l1.invoice_id,
                reactivated_invoices.child_invoices_reactivated_invoice_id) as final_invoice_id,
    coalesce(reactivated_child_invoices_l5.status,
                reactivated_child_invoices_l4.status,
                reactivated_child_invoices_l3.status,
                reactivated_child_invoices_l2.status,
                reactivated_child_invoices_l1.status,
                reactivated_invoices.parent_invoices_status) as final_status,
    dim_organization_contract.legal_company_name_clean,
    dim_organization_contract.netx_type,
    total_deposits_per_organization.standard_deposit_amount_usd,
    total_deposits_per_organization.shield_deposit_amount_usd,
    total_deposits_per_organization.total_deposit_net_position_amount_usd
from
    reactivated_invoices
    left join child_invoices as reactivated_child_invoices_l1
        on reactivated_invoices.child_invoices_reactivated_invoice_id = reactivated_child_invoices_l1.invoice_id
    left join child_invoices as reactivated_child_invoices_l2
        on reactivated_child_invoices_l1.reactivated_invoice_id = reactivated_child_invoices_l2.invoice_id
    left join child_invoices as reactivated_child_invoices_l3
        on reactivated_child_invoices_l2.reactivated_invoice_id = reactivated_child_invoices_l3.invoice_id
    left join child_invoices as reactivated_child_invoices_l4
        on reactivated_child_invoices_l3.reactivated_invoice_id = reactivated_child_invoices_l4.invoice_id
    left join child_invoices as reactivated_child_invoices_l5
        on reactivated_child_invoices_l4.reactivated_invoice_id = reactivated_child_invoices_l5.invoice_id
    left join balances_agg_usd
        on balances_agg_usd.profile_id = reactivated_invoices.child_invoices_contractor_profile_id
    left join dim_organization_contract
        on reactivated_invoices.contract_id = dim_organization_contract.contract_id
    left join total_deposits_per_organization
        on dim_organization_contract.organization_id = total_deposits_per_organization.organization_id
order by
    reactivated_invoices.parent_invoices_created_date desc