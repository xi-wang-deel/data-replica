-- stg_deel_employments_stream__payroll_report_columns

{{
  config(
    materialized = 'view',
    schema = 'deel_employments_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as payroll_report_column_id,

        -- IDs
        payroll_legal_entity_id,
        adjustment_payroll_report_column_id,
        payroll_report_sub_category_id,

        -- Strings
        type,
        employer_cost_type,
        status,
        tooltip,
        label,
        client_payroll_report_label,
        description,
        unit_of_measure,
        "_meta/op" as meta_op,
        system_name,

        -- Numerics
        item_order,

        -- Booleans
        is_global,
        is_recurring_in_offcycle,
        client_enabled,
        add_to_employer_cost,
        is_adjustable,
        can_be_recurring,
        deel_enabled,
        included_in_g2n_report,
        appears_on_g2n,
        appears_on_recurring_items,
        supported_in_payroll_report,

        -- Dates

        -- Timestamps

        -- Semi-structured data
        countries,

        -- Other
        updated_at,
        flow_published_at,
        created_at

    from {{ source('deel_employment_stream', 'payroll_report_columns_live') }}
    where "_meta/op" != 'd'
)

select *
from final
