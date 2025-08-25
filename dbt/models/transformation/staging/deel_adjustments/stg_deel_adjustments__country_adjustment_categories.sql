-- stg_deel_adjustments__country_adjustment_categories

{{
  config(
    materialized = 'view',
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as country_adjustment_category_id,
        adjustment_category_id,
        -- Strings
        country,
        active,
        g2n_label,
        payroll_report_column_system_name,
        is_taxable_old as is_taxable,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data
    from
        {{ source('deel_adjustments_stream', 'country_adjustment_categories') }}
    where "_meta/op" != 'd'
)

select *
from final
