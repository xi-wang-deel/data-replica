-- base_users_joined_to_cases.sql

{{
  config(
    materialized = 'view',
    schema = 'legalpad_product',
    tags = ['hourly', 'legalpad']
  )
}}

with
    users_clean as (
        select
            user_id,
            user_type,
            state,
            user_first_name,
            user_last_name,
            concat(
                stg_legalpad_product__users.user_first_name, ' ', stg_legalpad_product__users.user_last_name
            ) as user_full_name,
            email,
            date_joined,
            phone_number,
            last_updated_at,
            last_login
        from {{ ref("stg_legalpad_product__users") }}
        where
            user_type in ('Verified', 'Invited')
            and is_staff = false
            and is_active = true
            and is_superuser = false
    ),

    case_owners as (
        select
            stg_legalpad_product__users.user_id,
            concat(
                stg_legalpad_product__users.user_first_name, ' ', stg_legalpad_product__users.user_last_name
            ) as case_owner_name
        from {{ ref("stg_legalpad_product__users") }}
    ),

    stg_app2_customer_case as (
        select * from {{ ref("stg_legalpad_product__case") }}
    ),

    join_cases_to_owners as (
        select
            stg_app2_customer_case.questionnaire_id,
            stg_app2_customer_case.questionnaire_state,
            stg_app2_customer_case.questionnaire_status,
            stg_app2_customer_case.case_id,
            stg_app2_customer_case.form_id,
            stg_app2_customer_case.user_id,
            stg_app2_customer_case.visa_type,
            stg_app2_customer_case.created_at,
            stg_app2_customer_case.deleted_at,
            stg_app2_customer_case.im_spec_id,
            case_owners.case_owner_name,
            stg_app2_customer_case.updated_at,
            stg_app2_customer_case.attorney_id,
            stg_app2_customer_case.is_migrated,
            stg_app2_customer_case.petitioner_id,
            stg_app2_customer_case.last_updated_at,
            stg_app2_customer_case.migrated_case_id,
            stg_app2_customer_case.state_last_updated_at
        from stg_app2_customer_case
        left join
            case_owners on case_owners.user_id = stg_app2_customer_case.im_spec_id
    ),

    join_customers_to_cases as (
        select
            users_clean.user_id,
            users_clean.user_type,
            users_clean.state as user_state,
            users_clean.user_first_name,
            users_clean.user_last_name,
            users_clean.user_full_name,
            users_clean.email,
            users_clean.date_joined,
            users_clean.phone_number,
            users_clean.last_updated_at as user_last_updated_at,
            users_clean.last_login,
            join_cases_to_owners.questionnaire_id,
            join_cases_to_owners.questionnaire_state,
            join_cases_to_owners.questionnaire_status,
            join_cases_to_owners.case_id,
            join_cases_to_owners.form_id,
            join_cases_to_owners.visa_type,
            join_cases_to_owners.created_at,
            join_cases_to_owners.deleted_at,
            join_cases_to_owners.im_spec_id,
            join_cases_to_owners.case_owner_name,
            join_cases_to_owners.updated_at,
            join_cases_to_owners.attorney_id,
            join_cases_to_owners.is_migrated,
            join_cases_to_owners.petitioner_id,
            join_cases_to_owners.last_updated_at as case_last_updated_at,
            join_cases_to_owners.migrated_case_id,
            join_cases_to_owners.state_last_updated_at,
            concat(
                'https://www.beta.legalpad.io/client-management/userID=',
                users_clean.user_id,
                '/',
                join_cases_to_owners.case_id
            ) as app2_case_url
        from users_clean
        left join join_cases_to_owners on join_cases_to_owners.user_id = users_clean.user_id
        order by users_clean.user_id asc
    )

select *
from join_customers_to_cases
