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
        try_to_number(ytd_value::varchar) as ytd_value,
        try_to_number(qtd_value::varchar) as qtd_value,
        source::string as source,
        source_name,
        entry_method::string as entry_method,

        -- Booleans
        is_overwritten,

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

    from {{ source('deel_employment_stream', 'payroll_report_items') }}
    where "_meta/op" != 'd'
)

select *
from final
