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

        -- Strings
        category,
        description,
        sub_category,
        client_payroll_report_label,
        employer_cost_type,
        label,
        system_name,
        tooltip,
        type,
        unit_of_measure,

        -- Numerics
        category_order,
        item_order,
        sub_category_order,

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
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced,

        -- Semi-structured data
        countries

    from {{ source('deel_employment', 'payroll_report_columns') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_entity_id('payroll_legal_entity_id') }}
        and payroll_legal_entity_id not in ('70764', '86756', '85357', '84304', '84073', '79350', '73600', '68730', '62505', '95920', '96121', '44091', '55062')
)

select *
from final
