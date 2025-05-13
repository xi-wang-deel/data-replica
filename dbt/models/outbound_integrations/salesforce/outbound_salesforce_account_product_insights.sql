-- outbound_salesforce_account_product_insights.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'outbound_salesforce',
    tags = ['first_prepaid_invoice_payment_date']
) }}

with account_product_insights as (
    select * from {{ ref('fact_organization_product_monthly') }}
    {% if is_incremental() %} --noqa
        where reporting_month >= (select max(a.reporting_month) from {{ this }} as a) - interval '1 months'
    {% endif %}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['account_id', 'reporting_month', 'primary_product_code']) }} as unique_key,
        account_id,
        reporting_month,
        primary_product_code,
        sum(contracts_active_monthly) as contracts_active,
        sum(saas_revenue_usd) as saas_revenue,
        current_timestamp as updated_at
    from account_product_insights
    where account_id is not null
    group by all
    having contracts_active > 0 or saas_revenue > 0
)

select * from final
