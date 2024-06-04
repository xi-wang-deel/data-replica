{{ config(
    materialized = "view",
    schema = "simplesat",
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
    customer_json:custom_attributes:employee_profile_id::string as employee_profile_id,
    customer_json:custom_attributes:contractor_profile_id::string as contractor_profile_id,
    customer_json:custom_attributes:worker_profile_id::string as worker_profile_id,

    -- Strings
    customer_json:name::string as name,
    customer_json:email::string as email,
    customer_json:company::string as company,
    customer_json:custom_attributes:country::string as country,
    customer_json:custom_attributes:profile_type::string as profile_type,
    customer_json:custom_attributes:admin_payslip_link::string as admin_payslip_link,
    array_to_string(customer_json:tags::array, ', ') as tags,


    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    customer_json:custom_attributes:actual_start_date::string as actual_start_date,
    customer_json:custom_attributes:max_updated_date::string as max_updated_date


    -- Variants

    -- Custom



from
    customer_attributes
