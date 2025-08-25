-- stg_hofy_s3__users
{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with final as (

    select
        -- ids
        "deel_profile_uuid" as deel_profile_uuid,
        "deel_hris_profile_uuid" as deel_hris_profile_uuid,
        "organization_id" as organization_id,
        "user_id" as user_id,
        "zendesk_id" as zendesk_id,

        -- strings
        "country_code" as country_code,
        "country_name" as country_name,
        "work_email" as work_email_address,
        "personal_email" as personal_email_address,
        "email_target" as email_target,
        "hardware_allowance_currency" as hardware_allowance_currency,
        "hardware_policy_name" as hardware_policy_name,
        "organization_name" as organization_name,
        "region" as region,
        "state" as state,
        "user_name" as user_name,
        "work_email_domain" as work_email_domain,
        "seat_policy_type" as seat_policy_type,

        -- numerics
        "budget_used" as budget_used,
        "hardware_allowance_amount" as hardware_allowance_amount,

        -- booleans
        "dse_completed" as dse_completed,
        "has_been_equipped" as has_been_equipped,
        "has_been_equipped_with_laptop" as has_been_equipped_with_laptop,
        "has_logged_on" as has_logged_on,
        "has_logged_on_more_then_once" as has_logged_on_more_then_once,
        "is_core" as is_core,
        "is_manager" as is_manager,
        "is_offboarded" as is_offboarded,

        -- dates
        "created_date" as created_date,
        "employee_start_date" as employee_start_date,
        "first_dse_submission_date" as first_dse_submission_date,
        "lastest_dse_submission_date" as lastest_dse_submission_date,
        "offboarded_date" as offboarded_date,
        "user_first_contract_date" as user_first_contract_date,
        "user_first_laptop_contract_date" as user_first_laptop_contract_date,
        "user_last_laptop_contract_end_date" as user_last_laptop_contract_end_date,

        -- timestamps
        "first_login_at" as first_login_at,
        "last_login_at" as last_login_at,
        "offboarded_at" as offboarded_at

    from {{ source('hofy_s3', 'int_users') }}

)

select * from final
