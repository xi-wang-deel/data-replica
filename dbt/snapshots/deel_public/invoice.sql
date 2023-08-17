-- invoice.sql

{% snapshot deel_public__invoice_snapshot %}

{{ config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = 'invoice_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

with final as (
    select
        id as invoice_id,
        invoice_id as invoice_oid,
        contract_id,
        contractor_id as contractor_profile_id,
        user_id as profile_id,
        status,
        shield_shielded_status,
        amount,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_deleted
    from
        {{ source('deel_public', 'invoice') }}
)

select *
from final

{% endsnapshot %}
