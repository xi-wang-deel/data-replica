-- stg_deel_payroll_g2n__g2n_report_items_variance_automated_explanations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_g2n',
    unique_key = 'g2n_report_item_variance_automated_explanation_id',
    tags = ['hourly']
) }}


with final as (
    select
        -- IDs
        id::text as g2n_report_item_variance_automated_explanation_id,
        variance_id::text as g2n_report_item_variance_id,
        reason_id::text as g2n_report_item_variance_reason_id,

        -- Strings

        -- Numerics
        confidence,

        -- Booleans


        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_g2n', 'g2n_report_items_variance_automated_explanations') }}
    where _fivetran_deleted = false
)

select *
from final
