--int_targets_region_segment_monthly

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily']
) }}

with sqo_targets as (
    select *
    from {{ ref('stg_google_sheets_deel__horseman_subregion_sqo_targets') }}
    where product = 'GENERAL'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['target_month', 'region', 'subregion', 'segment']) }} as unique_key,
        target_month as reporting_month,
        region,
        subregion as sub_region,
        segment,
        sum(sqo_target) as opportunities_new_business_sales_qualified_target
    from
        sqo_targets
    group by all
)

select * from final
