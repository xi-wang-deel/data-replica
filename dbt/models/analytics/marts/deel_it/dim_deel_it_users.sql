-- dim_deel_it_users
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with users as (

    select *
    from {{ ref('int_deel_it_users') }}

),

deel_hris_profiles as (


    select
        hris_profile_id,
        hris_profile_oid,
        worker_id
    from {{ ref('stg_deel_public__hris_profiles') }}
),

final as (

    select
        users.deel_profile_uuid,
        users.deel_hris_profile_uuid,
        deel_hris_profiles.worker_id,
        users.organization_id,
        users.user_id,
        users.zendesk_id,

        -- strings
        users.country_code,
        users.country_name,
        users.work_email as work_email_address,
        users.personal_email as personal_email_address,
        users.email_target,
        users.hardware_allowance_currency,
        users.hardware_policy_name,
        users.organization_name,
        users.region,
        users.state,
        users.user_name,
        users.work_email_domain,
        users.seat_policy_type,

        -- numerics
        users.budget_used,
        users.hardware_allowance_amount,

        -- booleans
        users.dse_completed,
        users.has_been_equipped,
        users.has_been_equipped_with_laptop,
        users.has_logged_on,
        users.has_logged_on_more_then_once,
        users.is_core,
        users.is_manager,
        users.is_offboarded,

        -- dates
        users.created_date,
        users.employee_start_date,
        users.first_dse_submission_date,
        users.latest_dse_submission_date as lastest_dse_submission_date,
        users.offboarded_date,
        users.user_first_contract_date,
        users.user_first_laptop_contract_date,
        users.user_last_laptop_contract_end_date,

        -- timestamps
        users.first_login_at,
        users.last_login_at,
        users.offboarded_at

    from users
        left join deel_hris_profiles
            on users.deel_hris_profile_uuid = deel_hris_profiles.hris_profile_oid

)

select * from final
