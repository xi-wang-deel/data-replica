-- legalpad_salesforce_users.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales_legalpad',
    unique_key = 'user_id',
    tags = ['legalpad']
  )
}}

with salesforce_users as (
    select
        user_id,
        profile_id,
        first_name,
        last_name,
        name,
        company_name,
        division,
        department,
        title,
        email,
        alias,
        user_type,
        account_executive_c,
        deel_email_c,
        is_imm_att,
        is_imm_spec,
        last_login_date,
        created_date
    from
        {{ ref("stg_salesforce_legalpad__user") }}
)

select *
from salesforce_users
