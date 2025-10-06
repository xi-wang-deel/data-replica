-- cognism_account_user.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'cognism',
    on_schema_change = 'sync_all_columns',
    tags = ['salesforce']
) }}

with leads as (
    select
        lead_id as unique_key,
        cognism_id,
        first_name,
        last_name,
        email,
        linkedin_url,
        website
    from {{ ref('stg_salesforce_deel__leads') }}
    {% if is_incremental() %} --noqa
        where lead_created_at >= (select max(updated_at::date) from {{ this }}) --noqa
    {% endif %} --noqa
),

contacts as (
    select * from {{ ref('stg_salesforce_deel__contacts') }}
    {% if is_incremental() %} --noqa
        where contact_created_at >= (select max(updated_at::date) from {{ this }}) --noqa
    {% endif %} --noqa
),

accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

contacts_accounts as (
    select
        c.contact_id as unique_key,
        c.cognism_id,
        c.first_name,
        c.last_name,
        c.email,
        c.linkedin_url,
        a.account_website as website
    from
        contacts as c
        left join accounts as a
            on c.account_id = a.account_id
),

unioned as (
    select * from leads
    union distinct
    select * from contacts_accounts
),

final as (
    select
        *,
        current_timestamp as updated_at
    from unioned
)

select * from final
