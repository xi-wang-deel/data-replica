-- dim_deel_it_users

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select
        deel_profile_uuid,
        deel_hris_profile_uuid,
        organization_id,
        user_id,
        zendesk_id,

        -- strings
        country_code,
        country_name,
        work_email_address,
        personal_email_address,
        email_target,
        hardware_allowance_currency,
        hardware_policy_name,
        organization_name,
        region,
        state,
        user_name,
        work_email_domain,
        seat_policy_type,

        -- numerics
        budget_used,
        hardware_allowance_amount,

        -- booleans
        dse_completed,
        has_been_equipped,
        has_been_equipped_with_laptop,
        has_logged_on,
        has_logged_on_more_then_once,
        is_core,
        is_manager,
        is_offboarded,

        -- dates
        created_date,
        employee_start_date,
        first_dse_submission_date,
        lastest_dse_submission_date,
        offboarded_date,
        user_first_contract_date,
        user_first_laptop_contract_date,
        user_last_laptop_contract_end_date,

        -- timestamps
        first_login_at,
        last_login_at,
        offboarded_at

    from {{ ref('stg_hofy_s3__users') }}

)

select * from final
