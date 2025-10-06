-- eor_final_invoice_reports.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor']
) }}

with final as (
    select

        -- ID's
        eor_final_invoice_report_id,
        payroll_event_id,
        eor_contract_id,

        -- Strings
        support_doc,
        description,
        submitted_by,
        type,
        state,
        item_reason,

        -- Numerics
        amount,

        -- Timestamps
        created_at,
        deleted_at,
        updated_at

    from {{ ref('stg_deel_public__eor_final_invoice_reports') }}
)

select *
from final
