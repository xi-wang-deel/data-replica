-- outbound_salesforce_cross_sell_eligibility.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    tags = ['salesforce'],
) }}

with revenue as (
    select * from {{ ref('fact_revenues_base') }}
),

revenue_streams as (
    select * from {{ ref('stg_deel_revenue__revenue_streams') }}
),

products as (
    select * from {{ ref('stg_salesforce_deel__product_info') }}
),

primary_products_mapping as (
    select
        *,
        case
            when domain_product_name = 'MOB-EOR' then 'eor'
            else primary_product_code
        end as adjusted_primary_product_code
    from {{ ref('stg_seeds_business_units_product_code_mapping') }}
),

account_existing_products as (
    select
        r.account_id,
        p.product_name_id,
        max(r.revenue_date) as last_saas_revenue_date
    from
        revenue as r
        inner join revenue_streams as rs
            on r.revenue_stream_id = rs.revenue_stream_id
        inner join primary_products_mapping as ppm
            on r.primary_product_code = ppm.adjusted_primary_product_code
        inner join products as p
            on ppm.domain_product_name = p.product_code
    where
        (rs.is_saas or r.revenue_stream_id in (42, 111))
        and r.revenue_date >= current_date - 180
        and r.account_id is not null
    group by 1, 2
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['account_id', 'product_name_id']) }} as unique_key,
        null as organization_id,
        account_id,
        product_name_id,
        last_saas_revenue_date,
        null as product_category_comp,
        null as product_code,
        true as is_existing_product,
        current_timestamp as updated_at
    from account_existing_products
)

select * from final
