-- dim_client_method.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        client_method_id,
        profile_id,
        is_default,
        payment_method,
        payload,
        bank_details_name,
        bank_details_email,
        bank_details_currency,
        bank_details_legal_type,
        bank_details_account_number,
        created_at,
        updated_at
    from
        {{ ref('stg_deel_public__client_methods') }}
)

select *
from final
