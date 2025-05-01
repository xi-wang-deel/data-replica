-- cognism_account.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'account_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'cognism',
    on_schema_change = 'sync_all_columns',
    tags = ['salesforce']
) }}

with accounts as (
    select *
    from {{ ref('stg_salesforce_deel__accounts') }}
    {% if is_incremental() %} --noqa
        where account_created_at >= (select max(updated_at::date) from {{ this }}) --noqa
    {% endif %} --noqa
),

final as (
    select
        account_id,
        cognism_id,
        linkedin_url,
        account_website,
        case
            when account_website like '%www.%' then split_part(account_website, 'www.', 2)
            else account_website
        end as account_website_domain,
        current_timestamp as updated_at
    from accounts
)

select * from final
