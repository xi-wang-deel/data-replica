{% snapshot card_transactions_snapshot %}

{{ config(
    tags = ['hourly', 'card_snapshot', 'snapshot'],
    target_schema = 'deel_card',
    unique_key = 'card_transaction_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled

select 
    ct.id as card_transaction_id,
    ct.cardid as card_id,
    ifnull(ct.userid, cc.card_user_id) as card_user_id,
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
        when ct.posconditioncode = '' then null
        when ct.posconditioncode = '59' then 'digital'
        else 'in_person'
    end as transaction_type,
    ct.posconditioncode as pos_condition_code,
    nullif(ct.mcc, '')::int as mcc,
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

    ct.timestamp as transaction_at,
    ct.createdat as created_at,
    ct.updatedat as updated_at,
    ct.deletedat as deleted_at,
    ct._fivetran_deleted,
    ct._fivetran_synced
from 
    {{ source('deel_cards', 'transactions') }} ct
    left join {{ active_snapshot('cards_snapshot') }} cc
        on cc.card_id = ct.cardid
    join {{ active_snapshot('card_user_snapshot') }} cu
        on cu.card_user_id = ifnull(ct.userid, cc.card_user_id)
    left join {{ ref('card_mcc_codes') }} cmc
        on cmc.mcc = nullif(ct.mcc, '')::int

{% endsnapshot %}
