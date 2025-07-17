-- netsuite_accounts

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        account_id,
        account_number,
        parent_account_id,
        parent_account_number,

        -- Strings
        account_description,
        account_name,
        parent_account_name,
        account_type,
        subsidiary_country,
        subsidiary_name,
        subsidiary_full_name,
        parent_display_name,
        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced


        -- Semi-structured data

    from {{ ref('int_netsuite_accounts') }}
)

select * from final
