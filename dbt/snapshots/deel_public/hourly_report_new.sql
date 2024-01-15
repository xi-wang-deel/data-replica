{% snapshot deel_public__hourly_report_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

with final as (
    select
        id,
        contract_id,
        invoice_id,
        shield_source_invoice_id,
        shield_source_contract_id,
        reporter_id,
        reviewer_profile_id,
        remover_profile_id,
        deposit_id,
        payment_cycle_id,
        recurring_report_id,
        invoice_report_category_id,
        service_report_id,

        "WHEN",
        confirmed,
        description,
        status,

        bonus,
        amount,
        total,
        revenue,
        currency,

        filename,
        deel_commission,
        title,
        review_reason,
        reviewed_at,
        type,
        accounting_integrations_data,

        created_at,
        delete_reason,
        deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from
        {{ source('deel_public', 'hourly_report') }}
    where 1=2
)

select *
from final

{% endsnapshot %}
