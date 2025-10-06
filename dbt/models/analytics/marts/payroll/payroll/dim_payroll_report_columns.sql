-- dim_payroll_report_columns.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'payroll_report_column_id',
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        payroll_report_column_id,
        payroll_legal_entity_id,

        -- Strings
        description,
        sub_category,
        client_payroll_report_label,
        employer_cost_type,
        label,
        system_name,
        tooltip,
        type,
        unit_of_measure,
        replace(countries[0], '"', '')::string as countries,

        -- Numerics
        category_order,
        item_order,
        sub_category_order,

        -- Booleans
        add_to_employer_cost as is_added_to_employer_cost,
        appears_on_g2n,
        can_be_recurring,
        is_client_enabled,
        is_deel_enabled,
        is_included_in_g2n_report,
        is_adjustable,
        is_global,
        is_supported_in_payroll_report,

        -- Dates

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('stg_deel_employment__payroll_report_columns') }}
)

select *
from final
