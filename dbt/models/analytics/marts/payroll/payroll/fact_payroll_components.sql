-- fact_payroll_components.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly'],
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['le.legal_entity_id', 'pc.payroll_component_id']) }} as unique_key,
        le.legal_entity_name,
        le.country_code,
        le.legal_entity_id as payroll_legal_entity_id,
        lems.entity_mapping_status_id,
        lems.is_legal_entity_mapped,
        pc.payroll_component_id,
        case
            when lems.is_legal_entity_mapped = true then 'completed'
            when pc.payroll_component_id is not null then 'in_progress'
            when pc.payroll_component_id is null then 'not_started'
        end as entity_mapping_status,
        pc.title as payroll_component_title,
        pc.payroll_treatment_description,
        pc.created_at as payroll_component_created_at
    from {{ ref('dim_legal_entity') }} as le
        left join {{ ref('stg_deel_payroll_inputs_core__payroll_components') }} as pc
            on le.legal_entity_id = pc.legal_entity_id
        left join {{ ref('stg_deel_payroll_inputs_core__legal_entity_mapping_statuses') }} as lems
            on le.legal_entity_id = lems.legal_entity_id
)

select
    -- IDs
    unique_key,
    payroll_legal_entity_id,
    payroll_component_id,
    entity_mapping_status_id,


    -- Strings
    legal_entity_name,
    payroll_component_title,
    payroll_treatment_description,
    entity_mapping_status,
    country_code,

    -- Booleans
    is_legal_entity_mapped,

    -- Timestamps
    payroll_component_created_at

from final
