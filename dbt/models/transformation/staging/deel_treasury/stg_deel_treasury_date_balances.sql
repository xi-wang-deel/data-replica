-- stg_deel_treasury_date_balances.sql

{{ config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as balance_id,
        creator_id as creator_user_id,
        financial_account_id as financial_account_id,

        -- Strings
        creator_type as creator_type,
        case
            when financial_account_id is null
            then {{ dbt_utils.surrogate_key(['provider', 'name','currency']) }}
            else {{ dbt_utils.surrogate_key(['financial_account_id']) }}
        end as financial_account_key,
        provider,
        name,
        currency,

        -- Numerics
        balance as balance,
        usd_balance as balance_usd,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at as created_at,
        cast(null as timestamptz) as deleted_at,
        date as balance_date,
        _fivetran_deleted,
        _fivetran_synced


    from
         {{ source('deel_treasury', 'date_balances') }}
    where _fivetran_deleted = false
)

select *
from final
