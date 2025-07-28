-- int_deel_engage_order_form_seats
{{
  config(
    materialized = 'table',
    schema = 'engage',
    unique_key = 'unique_key',
    tags = ['daily', 'engage']
  )
}}

with dates as (
    select
        date,
        'hris_people_software' as business_unit,
        'eng' as primary_product_code
    from {{ ref('int_date') }}
    where
        date <= current_date()
),

seats as (
    select distinct
        organization_id::number(38, 0) as organization_id,
        committed_revenue_start_month,
        committed_revenue_end_month,
        committed_quantity
    from {{ ref('rpt_order_form_line_items') }}
    where product_code = 'ENG'
),

cross_join as (
    select distinct
        d.date,
        s.organization_id,
        s.committed_revenue_start_month,
        s.committed_revenue_end_month,
        s.committed_quantity
    from dates as d
        cross join seats as s
)

select
    {{ dbt_utils.generate_surrogate_key(['date', 'organization_id']) }} as unique_key,
    date,
    organization_id,
    sum(committed_quantity) as total_seats
from cross_join
where
    committed_revenue_start_month <= date
    and committed_revenue_end_month >= date
group by all
