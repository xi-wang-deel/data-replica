-- fact_revenues.sq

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
        b.org_product_lifecycle_status,
        b.is_new_contract,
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
        b.new_revenue_stream,
        b.governing_company

    from revenue as b
        left join first_deposit_or_payment_per_org as fdoppo
            on b.organization_id = fdoppo.organization_id
        left join {{ ref('dim_country') }} as c
            on fdoppo.legal_entity_country_code = c.alpha_2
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
