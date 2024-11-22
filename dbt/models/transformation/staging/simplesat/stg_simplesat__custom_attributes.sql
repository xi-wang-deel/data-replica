--stg_simplesat__custom_attributes.sql

{{ config(
    materialized = 'view',
    schema = 'simplesat',
    tags = ['simplesat']
) }}

with customer_attributes as (
    select
        id as session_id,
        parse_json(replace(customer, 'None', 'null')) as customer_json
    from {{ source('api', 'simplesat_responses') }}
)

select

    -- IDs
    session_id,
    customer_json:id::string as customer_id,
    customer_json:external_id::string as external_id,
    customer_json:custom_attributes:"Employee Profile ID"::string as employee_profile_id,
    customer_json:custom_attributes:"Contractor Profile ID"::string as contractor_profile_id,
    coalesce(
        customer_json:custom_attributes:"Worker Profile ID"::string,
        customer_json:custom_attributes:"contract.worker_profile_id"::string,
        customer_json:custom_attributes:"fact_contracts.worker_profile_id"::string
    ) as worker_profile_id,
    customer_json:custom_attributes:"Worker Profile Type"::string as worker_profile_type,

    -- Strings
    customer_json:name::string as name,
    customer_json:email::string as email,
    customer_json:company::string as company,
    customer_json:custom_attributes:"Country"::string as country,
    customer_json:custom_attributes:"Profile Type"::string as profile_type,
    customer_json:custom_attributes:"Admin Payslip Link"::string as admin_payslip_link,
    array_to_string(customer_json:tags::array, ', ') as tags,


    -- Numerics
    customer_json:custom_attributes:"MONTHS_SINCE_ACTIVE_FOR_NPS"::number as survey_cohort,

    -- Booleans

    -- Dates

    -- Timestamps
    customer_json:custom_attributes:"Actual Start Date"::string as actual_start_date,
    customer_json:custom_attributes:"Effective Date Date"::string as effective_start_date,
    customer_json:custom_attributes:"Max Updated Date"::string as max_updated_date


    -- Variants

    -- Custom



from
    customer_attributes
