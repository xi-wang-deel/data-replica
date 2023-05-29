{{
  config(
    materialized = 'view',
    database = env_var ('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'business_control',
    tags = ['hourly', 'business_control'],
) }}

with

--------- ###### Invoices ##########
dim_organization as (
    select
        organization_id,
        account_name

    from {{ ref('dim_organization') }}
    where total_contracts_ever > 0 or account_id is not null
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
        (case when child_invoices.is_paid_to_contractor then 'yes' else 'no' end) as child_invoices_is_paid_to_contractor,
        child_invoices.reactivated_invoice_id as child_invoices_reactivated_invoice_id,
        child_invoices.status as child_invoices_status,
        child_invoices.currency as child_invoices_currency,
        child_invoices.amount as child_invoices_amount,
        child_invoices.amount_usd as child_invoices_amount_usd,
        child_invoices.contractor_profile_id as child_invoices_contractor_profile_id,

        -- others
        automation_rules.name as automation_rules_name

    from {{ ref('fact_invoices') }} as child_invoices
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
    where (child_invoices.is_paid_to_contractor)
       and (parent_invoices.payment_method) != 'internal'
       and (parent_invoices.status) = 'failed'
       and ((child_invoices.is_parent_invoice) = false
            and (parent_invoices.is_parent_invoice) = true)
),

child_invoices as (
    select
        invoice_id,
        amount_usd,
        status,
        reactivated_invoice_id
    from {{ ref('fact_invoices') }}
),

--------- ###### Contract balance ##########
balances as (
    select
        t.profile_id,
        t.contract_id,
        date_trunc('day', t.created_at) as created_at,
        t.transaction_currency,
        t.transaction_type,
        iff(transaction_type = 'pay_out', t.amount_local_currency * -1, t.amount_local_currency) as amount_local_currency,

    -- profile
        p.profile_type as type,
        p.country as contractor_country,
        p.name as contractor_name,
        p.email as contractor_email,

    -- contract
        c.organization_id,
        case
           when c.organization_id = '3536' then 'deel'
           when c.contract_type_group = 'eor' then 'eor'
           else 'contractor'
        end as contract_type_group,
        c.job_title_id,
        c.seniority_level,
        c.contract_type,
        c.is_latest_contract_for_contractor,
        c.status as contract_status,
        c.timezone

--     from raw.deel_public.transaction as t
    from {{ ref('fact_transactions') }} as t
--     inner join raw.deel_public.profile as p
    inner join {{ ref('dim_profile') }} as p
        on p.profile_id = t.profile_id
    left join {{ ref('fact_contracts') }} as c
        on c.contract_id = t.contract_id
    where t.profile_id >= 0
),

last_transaction_currency as (
    select
        fact_transactions.transaction_currency,
        min(fact_transactions.created_at) as min_created_at
    from {{ ref('fact_transactions') }} as fact_transactions
    where transaction_type = 'pay_out'
    group by fact_transactions.transaction_currency
),

fx_rate_dec as (
    select
        fact_transactions.transaction_currency,
        avg(fact_transactions.currency_fx_rate) as currency_fx_rate
    from {{ ref('fact_transactions') }} as fact_transactions
    inner join last_transaction_currency
        on last_transaction_currency.min_created_at = fact_transactions.created_at
        and last_transaction_currency.transaction_currency = fact_transactions.transaction_currency
        and fact_transactions.transaction_type = 'pay_out'
    group by fact_transactions.transaction_currency
),

balances_agg as (
    select
        profile_id,
        contract_type_group,
        transaction_currency,
        sum(amount_local_currency) as net_position,
        sum(iff(transaction_type = 'pay_out', amount_local_currency,0)) as sum_pay_out,
        sum(iff(transaction_type = 'pay_in', amount_local_currency,0)) as sum_pay_in
    from balances
    group by
        profile_id,
        contract_type_group,
        transaction_currency
    order by net_position desc
),

balances_agg_usd as (
    select
        balances_agg.profile_id,
        balances_agg.transaction_currency,
        balances_agg.contract_type_group,
        fx_rate_dec.currency_fx_rate,
        balances_agg.net_position,
        balances_agg.net_position / fx_rate_dec.currency_fx_rate as net_position_usd,
        balances_agg.sum_pay_out / fx_rate_dec.currency_fx_rate as sum_pay_out_usd,
        balances_agg.sum_pay_in / fx_rate_dec.currency_fx_rate as sum_pay_in_usd

    from balances_agg
    left join fx_rate_dec
        on balances_agg.transaction_currency = fx_rate_dec.transaction_currency
    where balances_agg.contract_type_group = 'contractor'
)

--------- ####### Final query ########
select
    balances_agg_usd.profile_id,
    balances_agg_usd.transaction_currency,
    balances_agg_usd.contract_type_group,
    balances_agg_usd.currency_fx_rate,
    balances_agg_usd.net_position,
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
    reactivated_invoices.child_invoices_is_paid_to_contractor,
    reactivated_invoices.child_invoices_status,
    reactivated_invoices.child_invoices_currency,
    reactivated_invoices.child_invoices_amount,
    reactivated_invoices.child_invoices_amount_usd,
    reactivated_invoices.child_invoices_contractor_profile_id,
    reactivated_invoices.automation_rules_name,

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

    coalesce(reactivated_child_invoices_l5.amount_usd,
                reactivated_child_invoices_l4.amount_usd,
                reactivated_child_invoices_l3.amount_usd,
                reactivated_child_invoices_l2.amount_usd,
                reactivated_child_invoices_l1.amount_usd
                ) as final_amount_usd,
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
                reactivated_invoices.parent_invoices_status) as final_status
from reactivated_invoices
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
    and balances_agg_usd.transaction_currency = reactivated_invoices.child_invoices_currency
order by reactivated_invoices.parent_invoices_created_date desc