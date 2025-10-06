-- stg_deel_public__g2n_report_items_variances.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as g2n_report_item_variance_id,
        payroll_report_column_id,
        payroll_event_id,
        g2n_report_item_id,
        last_g2n_report_item_id,
        contract_id,

        -- Strings
        label,
        category,
        subcategory,
        status,

        -- Numerics
        value,
        last_value,
        difference,
        percentual_difference,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'g2n_report_items_variances') }}
    where _fivetran_deleted = false
)

select *
from final
