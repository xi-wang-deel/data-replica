-- base_users_joined_to_cases.sql
{{ config(materialized="view") }}

with
    stg_app2_users as (select * from {{ ref("stg_app2_users") }}),
    stg_app2_customer_case as (select * from {{ ref("stg_app2_customer_case") }}),
    users_clean as (
        select
            id,
            type,
            state,
            first_name,
            last_name,
            email,
            date_joined,
            phone_number,
            last_updated_at,
            last_login
        from stg_app2_users
        where
            type in ('Verified', 'Invited')
            and is_staff = false
            and is_active = true
            and is_superuser = false
    ),
    case_t as (
        select
            stg_app2_customer_case.id,
            stg_app2_customer_case.state,
            stg_app2_customer_case.status,
            stg_app2_customer_case.case_id,
            stg_app2_customer_case.form_id,
            stg_app2_customer_case.user_id,
            stg_app2_customer_case.visa_name,
            stg_app2_customer_case.created_at,
            stg_app2_customer_case.deleted_at,
            stg_app2_customer_case.im_spec_id,
            concat(
                stg_app2_users.first_name, ' ', stg_app2_users.last_name
            ) as case_owner_name,
            stg_app2_customer_case.updated_at,
            stg_app2_customer_case.attorney_id,
            stg_app2_customer_case.is_migrated,
            stg_app2_customer_case.petitioner_id,
            stg_app2_customer_case.last_updated_at,
            stg_app2_customer_case.migrated_case_id,
            stg_app2_customer_case.state_last_updated_at
        from stg_app2_customer_case
        left join
            stg_app2_users on stg_app2_users.id = stg_app2_customer_case.im_spec_id
    ),
    join_users_to_cases as (
        select
            users_clean.id as u_id,
            users_clean.type,
            users_clean.state as user_state,
            users_clean.first_name,
            users_clean.last_name,
            concat(users_clean.first_name, ' ', users_clean.last_name) as full_name,
            users_clean.email,
            users_clean.date_joined,
            users_clean.phone_number,
            users_clean.last_updated_at as user_last_updated_at,
            users_clean.last_login,
            case_t.id as q_id,
            case_t.state,
            case_t.status,
            case_t.case_id,
            case_t.form_id,
            case_t.user_id,
            case_t.visa_name,
            case_t.created_at,
            case_t.deleted_at,
            case_t.im_spec_id,
            case_t.case_owner_name,
            case_t.updated_at,
            case_t.attorney_id,
            case_t.is_migrated,
            case_t.petitioner_id,
            case_t.last_updated_at as case_last_updated_at,
            case_t.migrated_case_id,
            case_t.state_last_updated_at,
            concat(
                'https://www.beta.legalpad.io/client-management/userID=',
                users_clean.id,
                '/',
                case_t.case_id
            ) as app2_case_url
        from users_clean
        left join case_t on case_t.user_id = users_clean.id
        order by users_clean.id asc
    )
select *
from join_users_to_cases
