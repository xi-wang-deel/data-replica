-- stg_deel_employment__payroll_report_columns.sql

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
        id as payroll_report_column_id,
        payroll_legal_entity_id,
        payroll_report_sub_category_id,

        -- Strings
        -- no longer in source
        null::varchar as category,
        description,
        -- removed from source
        null::varchar as sub_category,
        client_payroll_report_label,
        employer_cost_type,
        label,
        system_name,
        tooltip,
        type,
        unit_of_measure,

        -- Numerics
        null::number as category_order,
        item_order,
        null::number as sub_category_order,

        -- Booleans
        add_to_employer_cost,
        appears_on_g2n,
        can_be_recurring,
        client_enabled as is_client_enabled,
        deel_enabled as is_deel_enabled,
        included_in_g2n_report as is_included_in_g2n_report,
        is_adjustable,
        is_global,
        supported_in_payroll_report as is_supported_in_payroll_report,
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        {{ fivetran_estuary_variant_mapping('countries') }} as countries

    from {{ source('deel_employment_stream', 'payroll_report_columns') }}
    where
        "_meta/op" != 'd'
        and {{ filter_out_test_entity_id('payroll_legal_entity_id') }}
)

select *
from final
