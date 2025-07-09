-- dim_usp_addresses.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'employment_id',
    schema = 'payroll',
    tags = ['daily']
) }}

/* one employment id, cm0bkoklf03pmvd01cjta7l56, has two active values. Getting the most recent one */
with dedup_employee_address as (
    select *
    from {{ ref('stg_deel_legal_entity__employee_addresses') }}
    where
        is_pending = false
        and end_date is null
    qualify row_number() over (partition by employment_id, is_pending, end_date order by updated_at desc) = 1
),

final as (
    select
        -- IDs
        ee.employment_id,
        ee.employee_id,
        ee.contract_id,
        ee.contract_oid,
        ee.payroll_legal_entity_id,
        ee.payroll_settings_id,

        -- Strings
        contract_address.country as contract_country,
        home_address.country as home_country,
        ewla.country as work_location_physical_country,
        work_address.country as work_country,
        contract_address.state as contract_state,
        home_address.state as home_state,
        ewla.state as work_location_physical_state,
        work_address.state as work_state,
        contract_address.city as contract_city,
        home_address.city as home_city,
        ewla.city as work_location_physical_city,
        work_address.city as work_city,
        contract_address.street as contract_street,
        home_address.street as home_street,
        ewla.street as work_location_physical_street,
        work_address.street as work_street,
        contract_address.zip as contract_zip,
        home_address.zip as home_zip,
        ewla.zip as work_location_physical_zip,
        work_address.zip as work_zip,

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
        ), ', , , , ') as full_home_address,

        nullif(concat(
            coalesce(ewla.country, ''), ', ',
            coalesce(ewla.state, ''), ', ',
            coalesce(ewla.city, ''), ', ',
            coalesce(ewla.street, ''), ', ',
            coalesce(ewla.zip, '')
        ), ', , , , ') as full_work_location_physical_address,

        nullif(concat(
            coalesce(work_address.country, ''), ', ',
            coalesce(work_address.state, ''), ', ',
            coalesce(work_address.city, ''), ', ',
            coalesce(work_address.street, ''), ', ',
            coalesce(work_address.zip, '')
        ), ', , , , ') as full_work_address,

        ewl.state_jurisdiction,
        ewl.local_jurisdiction,

        -- Numerics
        -- Booleans
        ewl.is_wfh

        -- Dates

        -- Timestamps

    from {{ ref('int_deel_employment_enriched') }} as ee
        inner join {{ ref('int_contracts') }} as c
            on ee.contract_oid = c.contract_oid
        left join dedup_employee_address as ea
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
        c.is_active_now = true
        and ee.has_embedded_payroll_enabled = true -- true = is USP contract
)

select *
from final
