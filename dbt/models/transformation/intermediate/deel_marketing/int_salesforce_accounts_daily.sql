-- int_salesforce_accounts_daily.sql

{{ config(
    schema = 'marketing',
    materialized = 'incremental',
    unique_key = 'account_date_id',
    tags = ['salesforce']
) }}

with accounts as (
    select *
    from {{ ref('stg_salesforce_deel__accounts_daily') }}

    {% if is_incremental() %}
    where partition_date > (select max(partition_date) from {{ this }})
    {% endif %}
),

final as (
    select
        {{ dbt_utils.surrogate_key(['id', 'partition_date']) }} as account_date_id,
        id as account_id,
        partition_date,
        owner_id as account_owner_id,
        onboarding_manager_account_owner_c as account_onboarding_manager_id,
        stage_c as stage
    from accounts
)

select * from final
