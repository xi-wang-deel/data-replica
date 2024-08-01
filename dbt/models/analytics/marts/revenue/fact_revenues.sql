-- fact_revenues.

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"],
) }}

with revenue as (
    select *
    from {{ ref('fact_revenues_base') }}
),

last_profile_activity as (
    select distinct
        profile_id,
        revenue_stream_id,
        to_char(sales_revenue_date, 'YYYY-MM') as sales_revenue_date
    from revenue
    where
        revenue_date < to_char(current_timestamp(), 'YYYY-MM-01')
        and profile_id is not null
),

is_coming_from_partnership as (
    select distinct
        psa.organization_id,
        first_value(sso.shared_partner_ref_code) ignore nulls
            over (partition by psa.organization_id order by sso.opportunity_created_date asc)
            as partner_ref_code
    from {{ ref('stg_deel_public__salesforce_accounts') }} as psa
        inner join {{ ref('active_salesforce_accounts') }} as ssa
            on psa.sf_account_id = ssa.account_id
        inner join {{ ref('salesforce_model') }} as sso
            on ssa.account_id = sso.account_id
    where
        sso.shared_partner_ref_code is not null
),

first_deposit_or_payment_per_org as (
    select
        organization_id,
        account_csm_segment,
        legal_entity_country_code,
        first_payment_date_including_deposits
    from {{ ref('base_organization') }}
),

final as (
    select
        b.revenue_date,
        b.sales_revenue_date,
        b.transaction_id,
        b.card_transaction_id,
        b.invoice_id,
        b.invoice_oid,
        b.contract_id,
        b.revenue_stream_id,
        b.profile_id,
        b.is_fake_account,
        b.team_id,
        b.organization_id,
        b.account_id,
        b.account_owner_id,
        b.previous_account_owner_id,
        irom.organization_revenue_status,
        iff(to_char(b.sales_revenue_date, 'YYYY-MM') < to_char(fdoppo.first_payment_date_including_deposits + interval '3 months', 'YYYY-MM'), true, false) as is_new_company, -- default Deel standard
        iff(
            to_char(b.sales_revenue_date, 'YYYY-MM') < to_char(fdoppo.first_payment_date_including_deposits + interval '1 months', 'YYYY-MM'),
            true,
            false
        ) as is_new_company_1mth,
        iff(
            to_char(b.sales_revenue_date, 'YYYY-MM') < to_char(fdoppo.first_payment_date_including_deposits + interval '2 months', 'YYYY-MM'),
            true,
            false
        ) as is_new_company_2mths,
        iff(
            to_char(b.sales_revenue_date, 'YYYY-MM') < to_char(fdoppo.first_payment_date_including_deposits + interval '4 months', 'YYYY-MM'),
            true,
            false
        ) as is_new_company_4mths,
        iff(
            to_char(b.sales_revenue_date, 'YYYY-MM') < to_char(fdoppo.first_payment_date_including_deposits + interval '6 months', 'YYYY-MM'),
            true,
            false
        ) as is_new_company_6mths,
        iff(
            to_char(b.sales_revenue_date, 'YYYY-MM') < to_char(fdoppo.first_payment_date_including_deposits + interval '12 months', 'YYYY-MM'),
            true,
            false
        ) as is_new_company_12mths,
        iff(
            icfp.organization_id is not null
            and to_char(
                b.sales_revenue_date, 'YYYY-MM') in (
                to_char(fdoppo.first_payment_date_including_deposits + interval '1 months', 'YYYY-MM'),
                to_char(fdoppo.first_payment_date_including_deposits + interval '2 months', 'YYYY-MM')
            ),
            true, false
        ) as is_new_company_2mths_partnerships, -- DR-3515 for partnerships take into account only first payment cycle
        b.is_new_contract,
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
        b.is_org_active_in_revenue_month,
        b.payment_method,
        b.invoice_amount_usd,
        b.is_pro_rata,
        b.pro_rata_percentage,
        b.revenue_in_local_currency,
        b.currency,
        b.fx_rate,
        b.revenue_in_usd,
        b.mrr_in_usd,
        b.arr_in_usd,
        b.revenue_key,
        b.is_revenue_switched,
        b.status,
        b.modification_category,
        fdoppo.account_csm_segment,
        c.deel_region,
        b.business_unit,
        b.new_revenue_type,
        b.revenue_category,
        b.new_revenue_stream

    from revenue as b
        left join first_deposit_or_payment_per_org as fdoppo
            on b.organization_id = fdoppo.organization_id
        left join {{ ref('dim_country') }} as c
            on fdoppo.legal_entity_country_code = c.alpha_2
        left join is_coming_from_partnership as icfp
            on b.organization_id = icfp.organization_id
        left join last_profile_activity as pa
            on
                b.profile_id = pa.profile_id
                and b.revenue_stream_id = pa.revenue_stream_id
                and pa.sales_revenue_date = to_char(b.sales_revenue_date - interval '1 month', 'YYYY-MM')
        left join {{ ref('int_retention_organization_monthly') }} as irom
            on
                b.organization_id = irom.organization_id
                and date_trunc('month', b.revenue_date) = irom.reporting_month
)

select *
from final
