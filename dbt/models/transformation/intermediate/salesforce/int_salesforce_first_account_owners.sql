-- int_salesforce_first_account_owners.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    full_refresh = false,
    schema = 'salesforce',
    tags = ['salesforce']
  )
}}

with accounts as (
    select *
    from {{ ref('stg_salesforce_deel__accounts') }}
    where
        account_owner_id is not null
        {% if is_incremental() %}
        and account_id not in (select max(account_id) from {{ this }}) -- noqa
        {% endif %}
),

final as (
    select
        account_id,
        account_owner_id as first_account_owner_id,
        current_timestamp as updated_at
    from accounts
)

select * from final
