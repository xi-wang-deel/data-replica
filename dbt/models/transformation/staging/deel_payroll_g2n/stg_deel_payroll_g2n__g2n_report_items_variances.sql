-- stg_deel_payroll_g2n__g2n_report_items_variances.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_g2n',
    unique_key = 'g2n_report_item_variance_id',
    tags = ['hourly']
) }}


with final as (
    select

        -- IDs
        id::text as g2n_report_item_variance_id,
        payroll_report_column_id,
        payroll_event_id,
        g2n_report_item_id::text as g2n_report_item_id,
        last_g2n_report_item_id::text as last_g2n_report_item_id,
        contract_id::text as contract_id,
        contract_oid,

        -- Strings
        label,
        category,
        subcategory,
        status::text as status,
        currency,

        -- Numerics
        value,
        last_value,
        difference,
        percentual_difference,

        -- Booleans

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        automated_explanation_ran_at::timestamp_ntz as automated_explanation_ran_at

        -- Semi-structured data

    from {{ source('deel_payroll_g2n', 'g2n_report_items_variances') }}
    where _fivetran_deleted = false
)

select *
from final
