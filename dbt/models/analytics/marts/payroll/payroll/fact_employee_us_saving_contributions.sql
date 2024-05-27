-- fact_employee_us_saving_contributions.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with items as (
    select
        iprc.legal_entity_id,
        pit.item_type,
        pit.input_unit_of_measure,
        iprc.payroll_report_column_id as input_payroll_report_column_id,
        oprc.payroll_report_column_id as output_payroll_report_column_id,
        col_input.payroll_report_column_id as input_column_id,
        col_output.payroll_report_column_id as output_column_id,
        col_input.label

    from
        {{ ref('stg_deel_payroll_processing_api__input_payroll_report_columns') }} as iprc
        left join
            {{ ref('stg_deel_payroll_processing_api__payslip_item_templates') }} as pit
            on iprc.payslip_item_template_id = pit.payslip_item_template_id
        left join
            {{ ref('stg_deel_payroll_processing_api__output_payroll_report_columns') }} as oprc
            on iprc.input_payroll_report_column_id = oprc.input_payroll_report_column_id
        left join
            {{ ref('stg_deel_employment__payroll_report_columns') }} as col_input
            on iprc.payroll_report_column_id = col_input.payroll_report_column_id
        left join
            {{ ref('stg_deel_employment__payroll_report_columns') }} as col_output
            on oprc.payroll_report_column_id = col_output.payroll_report_column_id
    where pit.item_type in ('401K', '401K_ROTH', 'FSA_DEPENDENT_CARE', 'FSA_HEALTH_CARE', 'FSA_LIMITED_PURPOSE', 'HSA')
),

employees as (
    select
        i.*,
        ee.employee_id,
        ee.first_name || ' ' || ee.last_name as employee_name,
        pe.payroll_event_id,
        emp.employment_id,
        epe.employment_payroll_event_id

    from items as i
        inner join {{ ref('stg_deel_employment__payroll_settings') }} as ps on ps.payroll_legal_entity_id::text = i.legal_entity_id
        inner join {{ ref('stg_deel_employment__payroll_events') }} as pe on ps.payroll_settings_id = pe.payroll_settings_id
        inner join {{ ref('stg_deel_employment__employment_payroll_events') }} as epe on pe.payroll_event_id = epe.payroll_event_id
        inner join {{ ref('stg_deel_employment__employments') }} as emp on epe.employment_id = emp.employment_id
        inner join {{ ref('stg_deel_employment__employees') }} as ee on emp.employee_id = ee.employee_id
),

join_all as (
    select
        e.*,
        in_item.value as input_value,
        ou_item.value::numeric as output_value

    from employees as e
        left join
            {{ ref('stg_deel_employment__payroll_report_items') }} as in_item
            on e.employment_payroll_event_id = in_item.employment_payroll_event_id and e.input_column_id = in_item.payroll_report_column_id
        left join
            {{ ref('stg_deel_employment__payroll_report_items') }} as ou_item
            on e.employment_payroll_event_id = ou_item.employment_payroll_event_id and e.output_column_id = ou_item.payroll_report_column_id

),

group_by as (
    select
        ja.legal_entity_id,
        ja.employee_id,
        ja.employee_name,
        ja.payroll_event_id,
        ja.employment_id,
        e.contract_oid,
        ja.employment_payroll_event_id,
        ja.item_type,
        ja.input_unit_of_measure,
        ja.label,
        ja.input_payroll_report_column_id,
        ja.input_value,
        sum(ja.output_value) as output_value

    from join_all as ja
        left join {{ ref('dim_gp_employments') }} as e
            on ja.employment_id = e.employment_id
        inner join {{ ref('stg_deel_employment__payroll_report_configurations') }} as prc
            on prc.payroll_report_column_id in (ja.input_column_id, ja.output_column_id)
    group by all
    having coalesce(sum(ja.output_value), 0) > 0
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['employee_id','payroll_event_id','input_payroll_report_column_id']) }} as unique_key,
        *
    from group_by
)

select * from final
