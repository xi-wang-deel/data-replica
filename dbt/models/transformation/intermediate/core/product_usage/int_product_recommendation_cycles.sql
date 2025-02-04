-- int_product_recommendation_cycles.sql
{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['core', 'product_data_hub'],
  )
}}

-- Group recommendations into intervals based on their occurrence
with recommendation_intervals as (
    select
        organization_id,
        product,
        rank,
        saved_date::date as saved_date,
        datediff('day', '2024-12-01', saved_date::date) - row_number() over (
            partition by organization_id, product
            order by saved_date
        ) as interval_group -- creates interval groups based on recommendation sequence
    from {{ ref('stg_data_science_deel__organization_product_recommendations_top5_daily') }}
),

-- Aggregate recommendations based on interval groups
grouped_recommendations as (
    select
        organization_id,
        product,
        interval_group,
        avg(rank) as avg_recommendation_rank,
        count(distinct saved_date) as recommendation_count,
        min(saved_date) as first_recommendation_date,
        max(saved_date) as last_recommendation_date
    from recommendation_intervals
    group by all
),

-- Assign a sequential cycle number to each recommendation period
recommendation_cycles as (
    select
        row_number() over (partition by organization_id, product order by first_recommendation_date) as cycle_number,
        organization_id,
        product,
        avg_recommendation_rank,
        recommendation_count,
        first_recommendation_date,
        last_recommendation_date
    from grouped_recommendations
)

select
    {{ dbt_utils.generate_surrogate_key(['cycle_number', 'organization_id', 'product']) }} as unique_key,
    *
from recommendation_cycles
