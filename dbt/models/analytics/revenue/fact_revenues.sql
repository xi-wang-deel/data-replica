{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"],
) }}

with account_owners as (
    select
        partition_date,
        account_id,
        account_owner_id,
        organization_id,
        first_account_owner_id
    from {{ ref('int_salesforce_accounts_daily') }}
),

first_account_owners as (
    -- We need a separate CTE that can be joined on organization_id only, for when revenue date comes before the org's
    -- first partition_date
    select
        organization_id,
        max(first_account_owner_id) as first_account_owner_id,
        max(account_id) as account_id
    from account_owners
    group by 1
),

base as (
    select
        r.revenue_date::date as revenue_date,
        r.sales_revenue_date,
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
        r.profile_created_date,
        round(r.revenue_in_local_currency, 2) as revenue_in_local_currency,
        r.currency,
        r.status,
        r.modification_category,
        i.amount_usd as invoice_amount_usd,
        round(r.fx_rate, 2) as fx_rate,
        round(r.revenue_in_usd, 8) as reve_in_usd,
        r.revenue_key,
        iff(i.pro_rata is not null, true, false) as is_pro_rata,
        i.pro_rata_percentage,
        rs.is_mrr,
        rs.is_arr,
        r.is_revenue_switched,
        count(*) over(partition by r.revenue_stream_id, to_char(r.revenue_date, 'YYYY-MM')) as rows_in_mth_per_rev_stream
    from
        {{ ref('fact_revenues_base') }} r
        left join {{ ref('dim_revenue_stream') }} rs
            on rs.revenue_stream_id = r.revenue_stream_id
        left join account_owners a
            on r.organization_id = a.organization_id
            and r.revenue_date::date = a.partition_date
        left join first_account_owners fao
            on r.organization_id = fao.organization_id
        left join {{ ref('base_invoices') }} i
            on r.invoice_id = i.invoice_id
    where
       (r.revenue_stream_id = 16 and ifnull(r.organization_id, 0) in (3536, 18019, 24217)) = false
       and (r.invoice_id != 3705248 or r.invoice_id is null) -- TODO change using refunds in the future
),

previous_account_owner_input as (
    select
        b.account_id,
        b.account_owner_id,
        to_char(b.revenue_date, 'YYYY-MM') as mth,
        to_char(b.revenue_date, 'DD') as dd,
        sum(b.reve_in_usd) as rev
    from base b
    group by 1,2,3,4
    qualify rank() over(partition by b.account_id, mth order by dd desc) = 1 -- Shuo's request: previous account owner, the one from the previous month or current active if there were not changes
    order by 1,3,4
),

final_previous_account_owner as (
    select distinct
        account_id,
        mth,
        coalesce(lag(account_owner_id) over(partition by account_id order by mth), account_owner_id) as previous_account_owner_id
    from previous_account_owner_input
),

first_revenue_date_per_contract as (
    select
        contract_id,
        min(sales_revenue_date) as first_revenue_date_per_contract
    from base
    group by 1
),

last_profile_activity as (
    select distinct
        profile_id,
        revenue_stream_id,
        to_char(sales_revenue_date, 'YYYY-MM') as sales_revenue_date
    from base
    where
        revenue_date < to_char(current_timestamp(), 'YYYY-MM-01')
        and profile_id is not null
),

fake_accounts_definition as ( -- fake: revenue generated only in one month, lower than $10, from domains listed by Shuo
    select
        base.profile_id,
        count(distinct to_char(base.sales_revenue_date, 'YYYY-MM')) as unique_revenue_months,
        sum(base.reve_in_usd) as reve_in_usd
    from base
        left join {{ ref('dim_profile') }} cl
            on cl.profile_id = base.profile_id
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
    from
        {{ ref('base_invoices') }} i
        left join {{ ref('stg_deel_public__teams') }} te
            on te.team_id = i.team_id
    where
        i.is_paid = true
    order by 1,2
),

is_coming_from_partnership as (
    select distinct
        psa.organization_id,
        first_value(sso.shared_partner_ref_code) ignore nulls over(partition by psa.organization_id order by sso.opportunity_created_date asc) as partner_ref_code
    from {{ ref('stg_deel_public__salesforce_accounts') }} psa
        join {{ ref('active_salesforce_accounts') }} ssa
            on ssa.account_id = psa.sf_account_id
        join {{ ref('salesforce_model') }} sso
            on sso.account_id = ssa.account_id
    where
        sso.shared_partner_ref_code is not null
),

first_deposit_or_payment_per_org as (
    select
        organization_id,
        first_payment_date_including_deposits
    from
        {{ ref('base_organization') }}
),

final as (
    select
        b.revenue_date,
        b.sales_revenue_date,
        iff(b.is_card_transaction = false, b.transaction_id, null) as transaction_id,
        iff(b.is_card_transaction = true, b.transaction_id, null) as card_transaction_id,
        b.invoice_id,
        b.invoice_oid,
        b.contract_id,
        b.revenue_stream_id,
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
        iff(to_char(b.sales_revenue_date, 'YYYY-MM') < to_char(fdoppo.first_payment_date_including_deposits + interval '3 months', 'YYYY-MM'), true, false) as is_new_company, -- default Deel standard
        iff(to_char(b.sales_revenue_date, 'YYYY-MM') < to_char(fdoppo.first_payment_date_including_deposits + interval '1 months', 'YYYY-MM'), true, false) as is_new_company_1mth,
        iff(to_char(b.sales_revenue_date, 'YYYY-MM') < to_char(fdoppo.first_payment_date_including_deposits + interval '2 months', 'YYYY-MM'), true, false) as is_new_company_2mths,
        iff(to_char(b.sales_revenue_date, 'YYYY-MM') < to_char(fdoppo.first_payment_date_including_deposits + interval '4 months', 'YYYY-MM'), true, false) as is_new_company_4mths,
        iff(to_char(b.sales_revenue_date, 'YYYY-MM') < to_char(fdoppo.first_payment_date_including_deposits + interval '6 months', 'YYYY-MM'), true, false) as is_new_company_6mths,
        iff(to_char(b.sales_revenue_date, 'YYYY-MM') < to_char(fdoppo.first_payment_date_including_deposits + interval '12 months', 'YYYY-MM'), true, false) as is_new_company_12mths,
        iff(icfp.organization_id is not null
            and to_char(b.sales_revenue_date, 'YYYY-MM') in (to_char(fdoppo.first_payment_date_including_deposits + interval '1 months', 'YYYY-MM'),
                                                             to_char(fdoppo.first_payment_date_including_deposits + interval '2 months', 'YYYY-MM')),
            true, false) as is_new_company_2mths_partnerships, -- DR-3515 for partnerships take into account only first payment cycle
        iff(to_char(b.sales_revenue_date, 'YYYY-MM') = to_char(frdpc.first_revenue_date_per_contract, 'YYYY-MM'), true, false) as is_new_contract,
            case
            when is_new_company = true then 'New activity'
            when pa.profile_id is not null then 'Returning revenue'
            else 'Upsell'
        end as revenue_activity_type,
        case is_new_company
            when true then 'New company'
            when false and pa.profile_id is not null then 'Existing company - returning revenue'
            when false and pa.profile_id is null then 'Existing company - upsell'
        end as company_description,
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
            when to_char(b.revenue_date, 'YYYY-MM') = '2023-04' and b.revenue_stream_id = 36 then b.reve_in_usd + (56069 / b.rows_in_mth_per_rev_stream)
            when to_char(b.revenue_date, 'YYYY-MM') = '2023-04' and b.revenue_stream_id = 52 then b.reve_in_usd + (133722 / b.rows_in_mth_per_rev_stream)
            else b.reve_in_usd
        end as revenue_in_usd,
        revenue_in_usd as mrr_in_usd,
        case
            when to_char(b.revenue_date, 'YYYY-MM') = '2023-03' and b.revenue_stream_id = 36 then (b.reve_in_usd * 12 + (100291 / b.rows_in_mth_per_rev_stream))
            when to_char(b.revenue_date, 'YYYY-MM') = '2023-04' and b.revenue_stream_id = 36 then (b.reve_in_usd + (56069 / b.rows_in_mth_per_rev_stream)) * 12
            when to_char(b.revenue_date, 'YYYY-MM') = '2023-03' and b.revenue_stream_id = 52 then (b.reve_in_usd * 12 - (367443 / b.rows_in_mth_per_rev_stream))
            when to_char(b.revenue_date, 'YYYY-MM') = '2023-04' and b.revenue_stream_id = 52 then (b.reve_in_usd * 12 + (33430 / b.rows_in_mth_per_rev_stream) + (133722 / b.rows_in_mth_per_rev_stream) * 12)
            else b.reve_in_usd * 12
        end as arr_in_usd,
        b.revenue_key,
        b.is_revenue_switched,
        b.status,
        b.modification_category
    from
        base b
        left join last_profile_activity pa
            on pa.profile_id = b.profile_id
            and pa.revenue_stream_id = b.revenue_stream_id
            and pa.sales_revenue_date = to_char(b.sales_revenue_date - interval '1 month', 'YYYY-MM')
        left join fake_accounts_definition fad
            on fad.profile_id = b.profile_id
        left join first_deposit_or_payment_per_org fdoppo
            on fdoppo.organization_id = b.organization_id
        left join first_revenue_date_per_contract frdpc
            on frdpc.contract_id = b.contract_id
        left join active_org_input aoi
            on aoi.organization_id = b.organization_id
            and to_char(b.sales_revenue_date, 'YYYY-MM') = to_char(aoi.activity_month, 'YYYY-MM')
        left join is_coming_from_partnership icfp
            on icfp.organization_id = b.organization_id
        left join final_previous_account_owner fpao
            on fpao.account_id = b.account_id
            and fpao.mth = to_char(b.revenue_date, 'YYYY-MM')
)

select *
from final
