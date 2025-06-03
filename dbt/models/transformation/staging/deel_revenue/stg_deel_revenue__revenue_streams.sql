-- stg_deel_revenue__revenue_streams.sql

{{ config(
    materialized = 'view',
    schema = 'deel_revenue',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        revenue_stream_id,

        -- Strings
        revenue_stream,
        description,
        revenue_category,
        bod_revenue_category,
        revenue_type,
        coalesce(business_unit, 'no_business_unit_attributed') as business_unit,
        primary_product_code,
        new_revenue_type,
        new_revenue_stream,
        recognition_date_source,
        governing_company,
        revenue_stream_code,

        -- Numbers
        active,

        -- Booleans
        coalesce(new_revenue_type = 'SaaS Subscription', false) as is_saas,
        is_recurring as is_mrr,
        is_recurring as is_arr,
        is_manual,
        is_recurring,
        new_revenue_stream rlike '.*Unrealized Commitment Fee$' as is_unrealized_commitment_fee,

        -- Dates
        valid_from,
        valid_to
    from {{ ref('revenue_streams') }}
)

select *
from final
