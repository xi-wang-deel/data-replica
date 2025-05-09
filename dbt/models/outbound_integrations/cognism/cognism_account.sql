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

cleaned_accounts as (
    select
        account_id,
        account_name,
        cognism_id,
        linkedin_url,
        account_website,
        case
            when account_website like '%www.%' then split_part(account_website, 'www.', 2)
            else account_website
        end as account_website_domain,
        regexp_replace(account_name, '\\.|\-|,|\||\&', '') as clear_account_name,
        split_part(split_part(regexp_replace(account_website, '(https?:\/\/|www\.)|\-', ''), '/', 1), '.', 1) as clear_account_website,
        split_part(split_part(regexp_replace(account_website_domain, '(https?:\/\/|www\.)|\-', ''), '/', 1), '.', 1) as clear_account_website_domain,
        replace(clear_account_name, ' ', '') as trimmed_account_name,
        regexp_replace(regexp_replace(clear_account_name, '\\b(\\w)\\w*\\b', '\\1', 1, 0, 'i'), '[^A-Za-z]', '', 1, 0) as account_name_initials,
        (
            trimmed_account_name ilike '%' || clear_account_website || '%'
            or clear_account_website ilike '%' || trimmed_account_name || '%'
            or clear_account_website ilike '%' || account_name_initials || '%'
        ) as is_valid_website,
        (
            trimmed_account_name ilike '%' || clear_account_website_domain || '%'
            or clear_account_website_domain ilike '%' || trimmed_account_name || '%'
            or clear_account_website_domain ilike '%' || account_name_initials || '%'
        ) as is_valid_website_domain,
        current_timestamp as updated_at
    from accounts
),

final as (
    select
        account_id,
        account_name,
        cognism_id,
        linkedin_url,
        case when is_valid_website then account_website end as account_website,
        case when is_valid_website_domain then account_website_domain end as account_website_domain,
        current_timestamp as updated_at
    from cleaned_accounts
)

select *
from final
