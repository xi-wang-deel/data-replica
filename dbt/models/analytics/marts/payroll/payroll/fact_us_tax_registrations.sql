-- fact_us_tax_registrations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with join_all as (
    select
        e.entity_registration_id,
        e.legal_entity_id,
        e.created_at as registration_created_at,
        e.agency_id,
        e.status as registration_status,
        a.name as agency_name,
        f.name as field_name,
        f.registration_output_field_id as field_id,
        f.data_type,
        f.description as field_description,
        f.dropdown_values,
        d.value as field_value,
        d.created_at as value_input_at,
        row_number()
            over (partition by e.entity_registration_id, e.agency_id, f.registration_output_field_id order by d.created_at desc nulls last)
            as rank_field_input


    from {{ ref('stg_deel_legal_entity__entity_registrations') }} as e
        left join {{ ref('stg_deel_tax_store__tax_registration_agencies') }} as a
            on e.agency_id = a.agency_id
        left join {{ ref('stg_deel_tax_store__registration_output_fields') }} as f
            on a.agency_id = f.registration_id
        left join {{ ref('stg_deel_legal_entity__entity_registration_details') }} as d
            on
                f.registration_output_field_id = d.registration_output_field_id
                and e.entity_registration_id = d.entity_registration_id
),

emp as (
    select
        e.payroll_legal_entity_id,
        e.employment_state,
        count(distinct a.contract_oid) as count_current_active_contracts,
        count(distinct e.contract_oid) as count_total_contracts_alltime,
        min(p.cycle_start_date) as first_cycle_of_state

    from {{ ref('dim_gp_employments') }} as e
        left join {{ ref('fact_gp_employments_activity') }} as a
            on
                e.contract_oid = a.contract_oid
                and a.activity_date = current_date()
        left join {{ ref('fact_employee_payroll_cycles') }} as p
            on e.contract_oid = p.contract_oid
    where e.employment_country = 'US'
    group by 1, 2
),

entity_state as (
    select
        {{ dbt_utils.generate_surrogate_key(['entity_registration_id', 'entity_registration_id', 'field_id']) }} as unique_key,
        entity_registration_id,
        legal_entity_id,
        registration_created_at,
        registration_status,
        agency_name,
        case when agency_name <> 'US_IRS' then substr(agency_name, 4, 2) end as tax_registration_state,
        agency_id,
        field_name,
        field_description,
        data_type,
        field_id,
        field_value,
        value_input_at as last_value_input_at
    from join_all
    where
        rank_field_input = 1
        and {{ filter_out_test_entity_id('legal_entity_id') }}
),

final as (
    select
        s.*,
        e.count_current_active_contracts,
        e.count_total_contracts_alltime,
        e.first_cycle_of_state,
        datediff(day, e.first_cycle_of_state, current_date()) as days_since_first_cycle

    from entity_state as s
        left join emp as e
            on
                s.tax_registration_state = e.employment_state
                and s.legal_entity_id = e.payroll_legal_entity_id
)

select *
from final
