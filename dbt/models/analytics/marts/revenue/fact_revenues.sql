-- fact_revenues.sql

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

organizations as (
    select
        organization_id,
        account_owner_region as region,
        account_owner_sub_region as sub_region,
        account_owner_segment as segment
    from {{ ref('base_organization') }}
),

final as (
    select
        b.revenue_date,
        b.sales_revenue_date,
        b.revenue_date_ts,
        b.line_item_id,
        b.line_item_type,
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
        coalesce(o.region, 'no_region_attributed') as region,
        coalesce(o.sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(o.segment, 'no_segment_attributed') as segment,
        b.business_unit,
        b.primary_product_code,
        b.new_revenue_type,
        b.revenue_category,
        b.new_revenue_stream,
        b.governing_company

    from revenue as b
        left join organizations as o
            on b.organization_id = o.organization_id
        left join {{ ref('int_retention_organization_monthly') }} as irom
            on
                b.organization_id = irom.organization_id
                and date_trunc('month', b.revenue_date) = irom.reporting_month
)

select *
from final
