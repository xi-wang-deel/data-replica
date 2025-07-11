-- stg_deel_employment__payroll_report_items.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payroll_report_item_id,
        payroll_report_column_id,
        employment_payroll_event_id,
        last_change_by,

        -- Strings
        value,
        ytd_value,
        qtd_value,
        source::string as source,
        source_name,
        entry_method::string as entry_method,

        -- Booleans
        is_overwritten,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_employment', 'payroll_report_items') }}
    where _fivetran_deleted = false
)

select *
from final
