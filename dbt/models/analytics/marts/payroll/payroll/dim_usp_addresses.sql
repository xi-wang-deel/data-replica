-- dim_usp_addresses.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'employment_id',
    schema = 'payroll',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ee.employment_id', 'ea.employee_address_id', 'contract_address.contract_address_id']) }} as unique_key,
        ee.employment_id,
        ee.employee_id,
        ee.contract_id,
        ee.contract_oid,
        ee.payroll_legal_entity_id,
        ea.employee_address_id,
        contract_address.contract_address_id,

        -- Strings
        contract_address.country as contract_country,
        home_address.country as employee_home_country,
        ewla.country as employee_work_location_physical_country,
        work_address.country as employee_work_country,
        contract_address.state as contract_state,
        home_address.state as employee_home_state,
        ewla.state as employee_work_location_physical_state,
        work_address.state as employee_work_state,
        contract_address.city as contract_city,
        home_address.city as employee_home_city,
        ewla.city as employee_work_location_physical_city,
        work_address.city as employee_work_city,
        contract_address.street as contract_street,
        home_address.street as employee_home_street,
        ewla.street as employee_work_location_physical_street,
        work_address.street as employee_work_street,
        contract_address.zip as contract_zip,
        home_address.zip as employee_home_zip,
        ewla.zip as employee_work_location_physical_zip,
        work_address.zip as employee_work_zip,

        nullif(concat(
            coalesce(contract_address.country, ''), ', ',
            coalesce(contract_address.state, ''), ', ',
            coalesce(contract_address.city, ''), ', ',
            coalesce(contract_address.street, ''), ', ',
            coalesce(contract_address.zip, '')
        ), ', , , , ') as full_contract_address,

        nullif(concat(
            coalesce(home_address.country, ''), ', ',
            coalesce(home_address.state, ''), ', ',
            coalesce(home_address.city, ''), ', ',
            coalesce(home_address.street, ''), ', ',
            coalesce(home_address.zip, '')
        ), ', , , , ') as full_employee_home_address,

        nullif(concat(
            coalesce(ewla.country, ''), ', ',
            coalesce(ewla.state, ''), ', ',
            coalesce(ewla.city, ''), ', ',
            coalesce(ewla.street, ''), ', ',
            coalesce(ewla.zip, '')
        ), ', , , , ') as full_employee_work_location_physical_address,

        nullif(concat(
            coalesce(work_address.country, ''), ', ',
            coalesce(work_address.state, ''), ', ',
            coalesce(work_address.city, ''), ', ',
            coalesce(work_address.street, ''), ', ',
            coalesce(work_address.zip, '')
        ), ', , , , ') as full_employee_work_address,

        ewl.state_jurisdiction as employee_state_jurisdiction,
        ewl.local_jurisdiction as employee_local_jurisdiction,

        -- Numerics
        -- Booleans
        ewl.is_wfh,
        ea.is_pending as is_employee_address_pending,
        ea.is_employee_address_active,

        -- Dates
        ea.start_date as employee_address_start_date,
        ea.end_date as employee_address_end_date,

        -- Timestamps
        ea.created_at as employee_address_created_at,
        ea.updated_at as employee_address_updated_at,
        contract_address.created_at as contract_address_created_at,
        contract_address.updated_at as contract_address_updated_at

    from {{ ref('int_deel_employment_enriched') }} as ee
        inner join {{ ref('int_contracts') }} as c
            on ee.contract_oid = c.contract_oid
        left join {{ ref('stg_deel_legal_entity__employee_addresses') }} as ea
            on ee.employment_id = ea.employment_id
        left join {{ ref('stg_deel_public__entity_work_locations') }} as ewl
            on ea.work_location_id = ewl.entity_work_location_id
        left join {{ ref('stg_deel_public__addresses') }} as home_address
            on ea.home_address_id = home_address.address_id
        left join {{ ref('stg_deel_public__addresses') }} as ewla
            on ewl.physical_address_id = ewla.address_id
        left join {{ ref('stg_deel_public__addresses') }} as work_address
            on ea.work_address_id = work_address.address_id
        left join {{ ref('int_contract_addresses') }} as contract_address
            on c.contract_id = contract_address.contract_id
    where
        ee.has_embedded_payroll_enabled = true -- true = is USP contract
)

select *
from final
