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

        "when" as "WHEN",
        confirmed,
        description,
        status,

        try_to_numeric(bonus::varchar, 38, 2) as bonus,
        try_to_numeric(amount::varchar, 38, 2) as amount,
        try_to_numeric(total::varchar, 38, 2) as total,
        try_to_numeric(revenue::varchar, 38, 2) as revenue,
        currency,

        filename,
        deel_commission,
        title,
        review_reason,
        reviewed_at::timestamp_tz as reviewed_at,
        type,
        null::variant as accounting_integrations_data,

        created_at::timestamp_ntz as created_at,
        delete_reason,
        deleted_at::timestamp_ntz as deleted_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from
        {{ source('deel_public_stream', 'hourly_report') }}
)

select *
from final

{% endsnapshot %}
