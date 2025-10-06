{% snapshot deel_employment__payout_packages_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_employment',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = true
  )
}}

    select
        {{ dbt_utils.star(source('deel_employment_stream', 'payout_packages'), except = ['updated_at', 'created_at', 'deleted_at', 'amount', 'creation_reasons']) }},
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        updated_at::timestamp_ntz as updated_at,
    created_at::timestamp_ntz as created_at,
    deleted_at::timestamp_ntz as deleted_at,
    try_to_number(amount::varchar) as amount,
    {{ fivetran_estuary_variant_mapping('creation_reasons') }} as creation_reasons
    from
        {{ source('deel_employment_stream', 'payout_packages') }}

{% endsnapshot %}
