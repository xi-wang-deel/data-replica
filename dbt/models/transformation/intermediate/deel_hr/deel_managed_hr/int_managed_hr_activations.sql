-- int_managed_hr_activations.sql

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['daily']
) }}

with country_activations as (
    select *
    from {{ ref('stg_deel_managed_hr__country_activations') }}
),

product_activations as (
    select *
    from {{ ref('stg_deel_managed_hr__product_activations') }}
),

first_mhr_invoice as (
    select
        revenues.organization_id,
        min(revenues.revenue_date) as first_organization_managed_hr_revenue_date
    from {{ ref('stg_deel_revenue__revenue_streams') }} as revenue_stream
        inner join {{ ref('fact_revenues_base') }} as revenues
            on
                revenue_stream.revenue_stream_id = revenues.revenue_stream_id
    where
        revenue_stream.revenue_stream = 'Managed HR Monthly Subscription'
    group by all
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['p.product_activation_id', 'c.country_activation_id']) }} as unique_key,
        c.country_activation_id,
        p.product_activation_id,
        p.organization_id,
        c.status_changed_by_user_id as country_status_changed_by_user_id,

        -- Strings
        c.status as country_status,
        p.status as product_status,
        c.country_code,

        -- Timestamps
        c.start_date as country_start_at,
        c.end_date as country_end_at,
        p.start_date as product_start_at,
        p.end_date as product_end_at,
        c.status_updated_at as country_status_updated_at,
        c.created_at as country_created_at,
        c.updated_at as country_updated_at,
        first_mhr_invoice.first_organization_managed_hr_revenue_date

    from
        product_activations as p

        left join country_activations as c
            on p.product_activation_id = c.product_activation_id

        left join first_mhr_invoice
            on p.organization_id = first_mhr_invoice.organization_id
)

select *
from final
