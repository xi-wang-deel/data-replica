-- benefits_off_cycle.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zapier',
    tags = ['daily']
) }}

with benefits_off_cycle as (

    select *
    from {{ ref('fact_ba_benefits_off_cycle_ingests') }}
    where status = 'PENDING'

),

final as (

    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key([
            'status',
            'country_code',
            'created_at',
            'benefit_name',
            'employee_selected_plan_name',
            'employee_selected_provider_name',
            'enrollment_status',
            'contract_oid',
            'type'
        ]) }} as benefits_off_cycle_id,

        -- IDs
        contract_oid,

        -- Strings
        status,
        country_code,
        benefit_name,
        employee_selected_plan_name,
        employee_selected_provider_name,
        enrollment_status,
        type,

        -- Numerics
        count(distinct contract_oid) as contract_count,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,

        -- Semi-structured data

        -- Other

    from benefits_off_cycle
    group by all

)

select *
from final
