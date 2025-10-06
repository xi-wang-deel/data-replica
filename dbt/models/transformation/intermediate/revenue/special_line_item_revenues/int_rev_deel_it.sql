--int_rev_deel_it.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly']
) }}

{% set deel_it_types = (
    'DEEL_IT_REPLACEMENT', 'DEEL_IT_PURCHASE', 'DEEL_IT_DEVICE_UNLOCK_FEE',
'DEEL_IT_LAPTOP_CONFIG', 'DEEL_IT_BYOD_ACTIVATION_FEE', 'DEEL_IT_IT_SERVICE_DESK', 'DEEL_IT_SHIPPING',
'DEEL_IT_EXPRESS_SHIPPING', 'DEEL_IT_CUSTOM_SHIPPING', 'DEEL_IT_STORE_AND_REUSE_CUSTOMER_OWNED_FEE', 'DEEL_IT_MDM',
'DEEL_IT_SAAS', 'DEEL_IT_STORE_AND_REUSE_FEE', 'DEEL_IT_STORE_AND_REUSE_CUSTOMER_OWNED_STORAGE_FEE',
'DEEL_IT_SERVICE_BUNDLE', 'DEEL_IT_END_OF_CONTRACT_PURCHASE', 'DEEL_IT_CANCELLATION', 'DEEL_IT_RENTAL', 'DEEL_IT_IT_SEAT',
'DEEL_IT_CUSTOM_SOURCING', 'DEEL_IT_REPAIR', 'DEEL_IT_APP_RESALE', 'DEEL_IT_BYOD_STORAGE_FEE', 'DEEL_IT_ACCESSORY_REPLACEMENT',
'DEEL_IT_PACKAGING', 'DEEL_IT_NON_DEEL_IT_DEVICE_CHARGE', 'DEEL_IT_EXTENDED_WARRANTY', 'DEEL_IT_STOREFRONT_FEE', 
'DEEL_IT_ENDPOINT_PROTECTION_FEES', 'DEEL_IT_IDENTITY_FEES')
    %}


with line_item as (
    select
        *,
        --counting the months allowing the proper revenue split for deferred
        case
            when date_trunc('month', date_service_start) = date_trunc('month', date_service_end) then 1
            else datediff('month', date_trunc('month', date_service_start), date_trunc('month', date_service_end))
        end as count_period_months,
        --date settings allowing the proper deferred period logic
        date_trunc('month', date_service_start) as date_join_service_start,
        case
            when date_trunc('month', date_service_start) = date_trunc('month', date_service_end)
                then date_trunc('month', date_service_end)
            else date_trunc('month', date_service_end) - 1
        end as date_join_service_end

    from {{ ref('stg_deel_public__invoice_line_item') }}
    where type in {{ deel_it_types }}
),

line_item_revenue_mapping as (
    select *
    from {{ ref('line_item_revenue_mapping') }}
    where line_item_revenue_source in ('special', 'deferred_special') and line_item_type in {{ deel_it_types }}
),

child_invoices as (
    select * from {{ ref('int_child_invoices') }} where status in ('open', 'pending', 'processing', 'paid') and organization_id != '3536'
),

dates as (
    select distinct date_trunc('month', date) as date_month
    from {{ ref('int_date') }}
),

final as (
    select
    -- IDs
        li.line_item_id,
        li.invoice_id,
        null as contract_id,
        ci.organization_id,
        mp.revenue_stream_id,

        -- Strings
        li.type,
        li.description,
        ci.currency,
        ci.status as invoice_status,
        li.billable_unit_key,
        li.billable_unit_value,

        -- Dates
        --Determining the different recognition dates
        ci.issued_at::date as revenue_date,
        ci.issued_at::date as sales_revenue_date,
        li.date_service_start,
        li.date_service_end,

        --Booleans
        --Determining the different recognition types separating them by blocks
        true as is_revenue_recognizable,

        --Numbers
        ci.conversion_rate,
        li.total as amount_in_local_currency,
        div0null(li.total, ci.conversion_rate) as revenue_in_usd

    from line_item as li
        left join child_invoices as ci
            on li.invoice_id = ci.invoice_id
        left join line_item_revenue_mapping as mp
            on li.type = mp.line_item_type
    where
        mp.line_item_revenue_source = 'special'
        and ci.status is not null

    union all

    select
    -- IDs
        li.line_item_id,
        li.invoice_id,
        null as contract_id,
        ci.organization_id,
        mp.revenue_stream_id,

        -- Strings
        li.type,
        li.description,
        ci.currency,
        ci.status as invoice_status,
        li.billable_unit_key,
        li.billable_unit_value,

        -- Dates
        --Determining the different recognition dates
        dd.date_month as revenue_date,
        dd.date_month as sales_revenue_date,
        li.date_service_start,
        li.date_service_end,

        --Booleans
        --Determining the different recognition types separating them by blocks
        true as is_revenue_recognizable,

        --Numbers
        ci.conversion_rate,
        li.total / li.count_period_months as amount_in_local_currency,
        div0null(amount_in_local_currency, ci.conversion_rate) as revenue_in_usd

    from line_item as li
        left join child_invoices as ci
            on li.invoice_id = ci.invoice_id
        left join line_item_revenue_mapping as mp
            on li.type = mp.line_item_type
        inner join dates as dd
            on dd.date_month between li.date_join_service_start and li.date_join_service_end
    where
        mp.line_item_revenue_source = 'deferred_special'
        and ci.status is not null
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['line_item_id', 'invoice_id', 'revenue_date']) }} as unique_key
from final
