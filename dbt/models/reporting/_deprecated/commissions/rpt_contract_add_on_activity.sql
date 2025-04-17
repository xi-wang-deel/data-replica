-- rpt_contract_add_on_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['daily'],
    enabled = false
) }}

with date_base as (
    select date_trunc(month, date) as activity_month
    from {{ ref('dim_date') }}
    where activity_month <= date_trunc(month, current_date())
),

product_usage as (
    select
        *,
        case
            when service_type = 'ongoing' then coalesce(deactivated_at, current_date())
            when service_type = 'one_off' then activated_at
        end as deactivated_at_clean
    from {{ ref('dim_product_usage') }}
    where
        product_category = 'contract_add_on'
        and organization_id is not null
    qualify row_number() over (partition by profile_id, contract_oid, product_type, is_active, product_id order by activated_at desc) = 1
)

select distinct
    date_base.activity_month,
    product_usage.*
from
    date_base
    left join product_usage
        on
            date_base.activity_month between date_trunc(month, product_usage.activated_at)
            and date_trunc(month, product_usage.deactivated_at_clean::date)
where product_usage.product_type is not null
