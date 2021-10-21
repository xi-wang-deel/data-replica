{% snapshot card_transactions_snapshot %}

{{ config(
    tags = ['card_snapshot', 'snapshot'],
    target_schema = 'deel_card',
    unique_key = 'card_transaction_id',
    strategy = 'check',
    check_cols = ['_fivetran_synced', 'transaction_at'],
  )
}}

-- Change the strategy back to timestamp

select 
    ct.id as card_transaction_id,
    ct.cardid as card_id,
    ifNull(ct.UserId, cc.card_user_id) as card_user_id,
    cu.contractor_id,

    ct.transactioncurrency as transaction_currency,
    ct.transactionamount as transaction_amount,
    ct.merchantname as merchant_name,
    ct.declinereason as decline_reason,
    lower(ct.type) as type, 
    lower(ct.status) as status,
    ct.ref,
    ct.accountamount as account_amount,
    ct.accountcurrency as account_currency,
    case
        when ct.posConditionCode = '' then null
        when ct.posConditionCode = '59' then 'digital'
        else 'in_person'
    end as transaction_type,
    ct.posconditioncode as pos_condition_code,
    nullIf(ct.mcc, '')::int as mcc,
    cmc.combined_description,
    cmc.irs_description,
    iff(cmc.irs_reportable = 'Yes', true, false) as is_irs_reportable,
    ct.terminalid as terminal_id,
    ct.merchantid as merchant_id,
    ct.merchantcity as merchant_city,
    ct.merchantcountry as merchant_country,

    ct.authcode as auth_code,
    ct.originalauthorizationcode as original_authorization_code,
    ct.retrievalreferencenumber as retrieval_reference_number,
    ct.posentrycapabilitycode as pos_entry_capability_code,
    
    ct.acquiringinstitutioncode as acquiring_institution_code,
    ct.acquirercountrycode as acquirer_country_code,

    "TIMESTAMP" as transaction_at,
    ct.createdat as created_at,
    ct.updatedat as updated_at,
    ct.deletedat as deleted_at,
    ct._fivetran_deleted,
    ct._fivetran_synced,
    current_timestamp() as dbt_snapshot_at
from 
    {{ source('postgres_rds_cards', 'transactions') }} ct
    left join {{ ref('cards_snapshot') }} cc
        on cc.card_id = ct.CardId
        and cc._fivetran_deleted is null
        and cc.deleted_at is null
        and cc.dbt_valid_to is null
    join {{ ref('card_user_snapshot') }} cu
        on cu.card_user_id = ifNull(ct.UserId, cc.card_user_id)
        and cu._fivetran_deleted is null
        and cu.deleted_at is null
        and cu.dbt_valid_to is null 
    left join {{ ref('card_mcc_codes') }} cmc
        on cmc.mcc = nullIf(ct.mcc, '')::int

{% endsnapshot %}