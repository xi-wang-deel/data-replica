{% snapshot treasury_external_financial_accounts_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    unique_key = 'external_financial_account_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
) }}


-- this snapshot is disabled

select 
    id as external_financial_account_id,
    externallegalentityid as external_legal_entity_id,
    iban,
    name,
    swift,
    accountnumber as account_number,
    metadata,

    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_treasury', 'external_financial_accounts') }}

{% endsnapshot %}
