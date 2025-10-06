-- dim_admin_profile_eor_contracts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['bi_daily']
) }}

with profiles_assigned_eor as (

    select
        unique_key,
        admin_profile_id,
        eor_contract_id
    from {{ ref('stg_deel_public__admin_profile_eor_contracts') }}

),

admin_profiles as (

    select
        admin_profile_id,
        user_id,
        admin_profile_full_name,
        admin_profile_email
    from {{ ref('dim_admin_profiles') }}

),

eor_contracts as (

    select
        eor_contract_id,
        is_active_now as is_contract_active,
        contract_country,
        created_at as contract_created_at,
        activated_at as contract_activated_at
    from {{ ref('int_eor_contracts') }}

),

final as (

    select
        eor_profiles.unique_key,
        eor_profiles.admin_profile_id,
        admin.user_id,
        eor_profiles.eor_contract_id,
        admin.admin_profile_full_name,
        admin.admin_profile_email,
        eor_contracts.contract_country,
        eor_contracts.is_contract_active,
        eor_contracts.contract_created_at,
        eor_contracts.contract_activated_at

    from profiles_assigned_eor as eor_profiles
        inner join admin_profiles as admin on eor_profiles.admin_profile_id = admin.admin_profile_id
        inner join eor_contracts on eor_profiles.eor_contract_id = eor_contracts.eor_contract_id

)

select *
from final
