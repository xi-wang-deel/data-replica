-- alert_pyg_report_null_blank_values.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

-- code below will return all rows:
    -- with null values;
    -- null or empty values in string columns;
    -- #VALUE! string value in COUNT_EMPLOYEES or COUNT_PAYSLIPS columns

with final as (
    {%- set source_relation = ref('stg_google_sheets_deel__paygroup_managed_payroll_input') -%}
    {%- set columns = adapter.get_columns_in_relation(source_relation) -%}

    select * exclude (fivetran_synced_at)
    from {{ source_relation }}
    where
        {%- set checks = [] -%}
        {%- for col in columns -%}
            {%- set col_name = '"' ~ col.name ~ '"' %}
            {%- set data_type = col.data_type | lower %}

            {%- if col.name in ['COUNT_EMPLOYEES', 'COUNT_PAYSLIPS'] -%}
                {%- do checks.append(col_name ~ " is null or trim(" ~ col_name ~ ") = '' or " ~ col_name ~ " = '#VALUE!'") -%}
            {%- elif 'char' in data_type or 'text' in data_type or 'string' in data_type -%}
                {%- do checks.append(col_name ~ " is null or trim(" ~ col_name ~ ") = ''") -%}
            {%- else -%}
                {%- do checks.append(col_name ~ " is null") -%}
            {%- endif -%}
        {%- endfor -%}

        {{ checks | join(' or ') }}
)

select *
from final
