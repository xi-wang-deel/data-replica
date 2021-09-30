{{config(
    materialized = "table",
    schema = "postgres_rds",
    tags = ["postgres_rds"]
)}}

select 
    ct.id, 
    ct.CardId as card_id,  -- withdrawals and deposits don't have a card_id
    coalesce(ct.UserId, cc.card_user_id) as card_user_id,
    cu.contractor_id,
    ct.createdAt as created_at,
    ct.updatedAt as updated_at,
    ct.transactionCurrency as transaction_currency,
    ct.transactionAmount as transaction_amount, 
    ct.accountCurrency as account_currency,
    ct.accountAmount as account_amount,
    ct.timestamp, 
    lower(ct.type) as type, 
    lower(ct.status) as status,
    lower(replace(ct.declineReason, '.', '')) as declined_reason,
    ct.authCode as auth_code,
    ct.merchantCountry as merchant_country,
    ct.merchantCity as merchant_city,
    ct.merchantId as merchant_id,
    ct.merchantName as merchant_name,
    case
        when ct.posConditionCode = '' then null
        when ct.posConditionCode = '59' then 'digital'
        else 'in_person'
    end as transaction_type,
    ct.acquirerCountryCode as acquirer_country_code,
    ct.mcc as mcc,
    cmc.combined_description,
    cmc.irs_description,
    case
        when cmc.irs_reportable = 'Yes' then 'true'
        else 'false'
    end as is_irs_reportable
from 
    {{ source('postgres_rds_cards', 'transactions') }} ct
    left join {{ ref('cards_cards') }} cc
        on cc.id = ct.CardId
    join {{ ref('cards_users') }} cu  -- filter to prod users
        on cu.id = coalesce(ct.UserId, cc.card_user_id)
    left join {{ ref('card_mcc_codes') }} cmc
        on cmc.mcc::varchar = ct.mcc
where ct.deletedAt is null
