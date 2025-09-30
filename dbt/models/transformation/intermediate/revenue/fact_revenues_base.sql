-- fact_revenues_base.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue'],
) }}


with account_owners as (
    select
        partition_date,
        account_id,
        account_owner_id,
        organization_id
    from {{ ref('int_salesforce_accounts_daily') }}
),

first_account_owners as (
    -- We need a separate CTE that can be joined on organization_id only, for when revenue date comes before the org's
    -- first partition_date 
    select
        sa.organization_id,
        fao.account_id,
        fao.first_account_owner_id
    from {{ ref('int_salesforce_first_account_owners') }} as fao
        left join {{ ref('stg_deel_public__salesforce_accounts') }} as sa
            on fao.account_id = sa.sf_account_id
),

base_invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_payment_statements'),
        ref('int_credit_notes'),
        ref('int_refund_statements'),
    ]) }}
),

invoices as (
    select
        i.invoice_id,
        i.team_id,
        i.is_paid,
        i.paid_at,
        i.amount_usd,
        atts.pro_rata,
        atts.pro_rata_percentage
    from base_invoices as i
        left join {{ ref('int_invoice_attributes') }} as atts
            on i.invoice_id = atts.invoice_id
),

base as (
    select
        r.revenue_date::date as revenue_date,
        r.revenue_date_ts,
        r.sales_revenue_date,
        r.line_item_id,
        r.line_item_type,
        r.revenue_stream_id,
        r.transaction_id,
        r.invoice_id,
        r.invoice_oid,
        r.contract_id,
        r.team_id,
        r.profile_id,
        r.organization_id,
        coalesce(a.account_id, fao.account_id) as account_id,
        coalesce(a.account_owner_id, fao.first_account_owner_id) as account_owner_id,
        r.is_card_transaction,
        r.revenue_stream_type,
        r.payment_method,
        round(r.revenue_in_local_currency, 2) as revenue_in_local_currency,
        r.currency,
        r.status,
        r.modification_category,
        i.amount_usd as invoice_amount_usd,
        round(r.fx_rate, 5) as fx_rate,
        round(r.revenue_in_usd, 8) as reve_in_usd,
        r.revenue_key,
        iff(i.pro_rata is not null, true, false) as is_pro_rata,
        i.pro_rata_percentage,
        rs.is_mrr,
        rs.is_arr,
        rs.primary_product_code,
        r.is_revenue_switched,
        r.governing_company,
        count(*) over (partition by r.revenue_stream_id, to_char(r.revenue_date, 'YYYY-MM')) as rows_in_mth_per_rev_stream
    from
        {{ ref('int_revenue_union') }} as r
        left join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on r.revenue_stream_id = rs.revenue_stream_id
        left join account_owners as a
            on
                r.organization_id = a.organization_id
                and r.revenue_date::date = a.partition_date
        left join first_account_owners as fao
            on r.organization_id = fao.organization_id
        left join invoices as i
            on r.invoice_id = i.invoice_id
    where
        r.revenue_date <= current_date()
        and (
            r.organization_id not in (220727)
            or r.organization_id is null
        ) --it's temporary due to the whitelabel revolut testing.
        --this org was created specially for the revolut whitelabel so don't affect revolut as client
        and r.is_refund = false
),

previous_account_owner_input as (
    select
        b.account_id,
        b.account_owner_id,
        b.organization_id,
        to_char(b.revenue_date, 'YYYY-MM') as mth,
        to_char(b.revenue_date, 'DD') as dd,
        sum(b.reve_in_usd) as rev
    from base as b
    group by 1, 2, 3, 4, 5
    qualify rank() over (partition by b.account_id, mth, b.organization_id order by dd desc) = 1 -- Shuo's request: previous account owner, the one from the previous month or current active if there were not changes
    order by 1, 3, 4
),

final_previous_account_owner as (
    select distinct
        account_id,
        organization_id,
        mth,
        coalesce(lag(account_owner_id) over (partition by account_id, organization_id order by mth), account_owner_id) as previous_account_owner_id
    from previous_account_owner_input
),

first_revenue_date_per_contract as (
    select
        contract_id,
        min(sales_revenue_date) as first_revenue_date_per_contract
    from base
    group by 1
),

fake_accounts_definition as ( -- fake: revenue generated only in one month, lower than $10, from domains listed by Shuo
    select
        base.profile_id,
        count(distinct to_char(base.sales_revenue_date, 'YYYY-MM')) as unique_revenue_months,
        sum(base.reve_in_usd) as reve_in_usd
    from base
        left join {{ ref('stg_deel_public__profile') }} as cl
            on
                base.profile_id = cl.profile_id
                and cl.domain in ('gmail', 'hotmail', 'me', 'yahoo', 'qq', 'outlook', 'live')
    where
        cl.profile_id is not null
    group by 1
    having
        sum(base.reve_in_usd) < 10
        and count(distinct to_char(base.sales_revenue_date, 'YYYY-MM')) = 1
),

active_org_input as ( -- should be taken from fact_organization_activity but had a cycle
    select distinct
        te.organization_id,
        date_trunc('month', i.paid_at) as activity_month
    from invoices as i
        left join {{ ref('stg_deel_public__teams') }} as te
            on i.team_id = te.team_id
    where
        i.is_paid = true
    order by 1, 2
),

final as (
    select
        b.revenue_date,
        b.revenue_date_ts,
        b.sales_revenue_date,
        b.line_item_id,
        b.line_item_type,
        iff(b.is_card_transaction = false, b.transaction_id, null) as transaction_id,
        iff(b.is_card_transaction = true, b.transaction_id, null) as card_transaction_id,
        b.invoice_id,
        b.invoice_oid,
        b.contract_id,
        b.revenue_stream_id,
        b.revenue_stream_type,
        b.profile_id,
        case
            when fad.profile_id is not null then 1
            else 0
        end as is_fake_account,
        b.team_id,
        b.organization_id,
        b.account_id,
        b.account_owner_id,
        fpao.previous_account_owner_id,
        iff(to_char(b.sales_revenue_date, 'YYYY-MM') = to_char(frdpc.first_revenue_date_per_contract, 'YYYY-MM'), true, false) as is_new_contract,
        iff(aoi.activity_month is not null, true, false) as is_org_active_in_revenue_month,
        b.payment_method,
        b.invoice_amount_usd,
        b.is_pro_rata,
        b.pro_rata_percentage,
        b.revenue_in_local_currency,
        b.currency,
        b.fx_rate,
        /*
            manual modifications to ARR / Revenues provided every month by Dor/PHB here: https://docs.google.com/spreadsheets/d/1KPG0VQN1DfaoyyccdCJzTQk139BhYDbMGyCseQJrUkQ/edit#gid=0
        */
        case
            when
                to_char(b.revenue_date, 'YYYY-MM') = '2023-04' and b.revenue_stream_id = 36
                then b.reve_in_usd + (56069 / b.rows_in_mth_per_rev_stream)
            when
                to_char(b.revenue_date, 'YYYY-MM') = '2023-04' and b.revenue_stream_id = 52
                then b.reve_in_usd + (133722 / b.rows_in_mth_per_rev_stream)
            else b.reve_in_usd
        end as revenue_in_usd,
        iff(rs.is_recurring, revenue_in_usd, 0) as mrr_in_usd,
        iff(rs.is_recurring, revenue_in_usd * 12, 0) as arr_in_usd,
        b.revenue_key,
        b.is_revenue_switched,
        b.status,
        b.modification_category,
        src.org_product_lifecycle_status,
        rs.business_unit,
        rs.primary_product_code,
        rs.new_revenue_type,
        rs.revenue_category,
        rs.new_revenue_stream,
        b.governing_company
    from
        base as b
        left join fake_accounts_definition as fad
            on b.profile_id = fad.profile_id
        left join first_revenue_date_per_contract as frdpc
            on b.contract_id = frdpc.contract_id
        left join active_org_input as aoi
            on
                b.organization_id = aoi.organization_id
                and to_char(b.sales_revenue_date, 'YYYY-MM') = to_char(aoi.activity_month, 'YYYY-MM')
        left join final_previous_account_owner as fpao
            on
                b.account_id = fpao.account_id
                and b.organization_id = fpao.organization_id
                and fpao.mth = to_char(b.revenue_date, 'YYYY-MM')
        left join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on b.revenue_stream_id = rs.revenue_stream_id
        left join {{ ref('int_organization_lifecycle_status_monthly') }} as src
            on
                b.organization_id = try_to_number(src.organization_id)
                and date_trunc('month', b.revenue_date) = src.reporting_month
                and b.primary_product_code = src.primary_product_code
                and rs.business_unit = src.business_unit
)

select *
from final
