{% snapshot treasury_financial_accounts_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'financial_account_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}


-- this snapshot is disabled

select 
    id as financial_account_id,
    deellegalentityid as treasury_legal_entity_id,
    iban,
    accountuse as account_use,
    accounttype as account_type,
    swift,
    accountnumber as account_number,
    --isactive as is_active,
    currencyid as currency_id,
    financialinstitutionid as financial_institution_id,
    routingnumber as routing_number,
    name,
    openingdate as opening_date,
    closing_date as closing_date,
    accountstatus as account_status,

    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_treasury', 'financial_accounts') }}

{% endsnapshot %}
