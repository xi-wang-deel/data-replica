-- stg_deel_public__g2n_report_mapping_snapshots

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as g2n_report_mapping_id,

        -- IDs
        payroll_report_column_id,
        g2n_report_id,

        -- Strings
        invoice_line_item_type,
        label,
        unit_of_measure,
        sub_category_name,
        category_name,

        -- Numerics
        item_order,
        sub_category_order,
        category_order,

        -- Booleans
        appears_on_g2n,
        included_in_g2n_report,

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'g2n_report_mapping_snapshots') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
