-- netsuite_invoice_mapping.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        transaction_line_id,
        invoice_id,
        adjusted_invoice_id,
        journal_entry_id,

        -- Strings
        transaction_line_categories,
        category,
        sub_category,
        adjusted_invoice_id_pick,
        invoice_type

    from {{ ref('int_netsuite_invoice_mapping') }}
)

select *
from final
