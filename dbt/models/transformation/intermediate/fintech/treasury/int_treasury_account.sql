-- int_treasury_account

{{ config(
    materialized = 'table',
    unique_key = 'financial_account_id',
    schema = 'fintech',
    tags = ['hourly']
) }}

with

treasury__accounts_agg as (
    select
        tfa.financial_account_id,
        tfa.opening_date,
        tfa.closing_date,
        count(ftt.financial_transaction_id) as total_transactions,
        count(iff(ftt.created_at < tfa.opening_date, ftt.financial_transaction_id, null)) as total_transactions_before_opening_date,
        count(iff(ftt.created_at > tfa.closing_date, ftt.financial_transaction_id, null)) as total_transactions_after_closing_date
    from
        {{ ref('stg_deel_treasury__accounts') }} as tfa
        left join {{ ref('int_treasury_transactions') }} as ftt
            on tfa.financial_account_id = ftt.financial_account_id
    group by 1, 2, 3
),

final as (
    select
    -- IDs
        tfa.financial_account_id,
        tfa.financial_institution_id,
        tfa.treasury_legal_entity_id,
        tfa.netsuite_account_id,
        tfa.master_financial_account_id,
        tfa.iban,
        tfa.swift,
        tfa.account_number,
        tfa.routing_number,
        -- Strings
        tc.code as currency_code,
        tc.name as currency_name,
        tc.type as currency_type,
        tfa.account_use,
        tfa.account_type,
        tfa.account_status,
        tfa.name,
        case
            when lower(tfa.name) like '%roots%' then 'roots'
            when lower(tfa.name) like '%legalpad%' then 'legalpad'
            when lower(tfa.name) like '%paygroup%' then 'paygroup'
            when lower(tfa.name) like '%zeitgold%' then 'zeitgold'
            when lower(tfa.name) like '%capbase%' then 'capbase'
            else 'deel'
        end as account_deel_group,

        -- Numerics
        taa.total_transactions,
        taa.total_transactions_before_opening_date,
        taa.total_transactions_after_closing_date,
        -- Booleans
        tfa.account_status = 'Active' as is_active,
        coalesce(
            tfa.financial_institution_id = 2099         -- Deel's FBO accounts reflection of all the sub-accounts.
            or tfa.master_financial_account_id = 7383,  -- Alviere accounts (sub-accounts)
            false)
            as is_subledger_account,
        -- Dates
        tfa.opening_date,
        tfa.closing_date,
        -- Timestamps
        tfa.created_at
    -- Semi-structured data

    from {{ ref('stg_deel_treasury__accounts') }} as tfa
        left join {{ ref('stg_deel_treasury__currencies') }} as tc
            on tfa.currency_id = tc.currency_id
        left join treasury__accounts_agg as taa
            on tfa.financial_account_id = taa.financial_account_id
)

select * from final
