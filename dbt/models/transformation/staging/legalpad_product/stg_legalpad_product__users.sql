--stg_legalpad_product__users.sql

{{
  config(
    materialized = 'view',
    schema = 'product_legalpad',
    tags = ['legalpad_product']
  )
}}

with source as (
    select
        -- ids
        id as user_id,
        role_id as user_role_id,

        -- strings
        type as user_type,
        first_name as user_first_name,
        last_name as user_last_name,
        concat(user_first_name, ' ', user_last_name) as user_full_name,
        email as email,
        state as user_state,
        old_email as old_email,

        -- booleans
        is_active as is_active,
        is_verified as is_verified,
        is_superuser as is_superuser,
        is_test as is_test,
        is_staff as is_staff,
        concat(user_first_name, ' ', user_last_name) in (
            'Grigor Gevorgyan',
            'Michelle Shum',
            'Grigor Gevorgyan Grigor Gevorgyan',
            'Georgi Test',
            'Mariam Zatikyan',
            'Mer Meri',
            'Elina Arzumanyan',
            'Elin Arz',
            'ElinELIN Arz',
            'Elin arz',
            'Elin El changed'
        ) as is_test_user,

        -- numerics
        phone_number as phone_number,
        login_attempts as login_attempts,

        -- dates
        date_joined as date_joined,
        last_login as last_login,
        last_log_in as last_log_in,
        last_updated_at as user_last_updated_at,
        _fivetran_synced
    from {{ source('app2', 'user_userprofile') }}
)

select *
from source
