{% snapshot deel_mobility__subscriptions_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_mobility',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_mobility_stream', 'subscriptions'),
    except=['management_fee', 'management_fee_local_currency', 'CREATED_AT', 'UPDATED_AT']) }},
    cast(null as timestamptz) as deleted_at,
    _record_merged_at::timestamp_tz as _fivetran_synced,
    "_meta/op" = 'd' as _fivetran_deleted,
    parse_json(management_fee) as management_fee,
    parse_json(management_fee_local_currency) as management_fee_local_currency,
    created_at::timestamp_ntz as created_at,
    updated_at::timestamp_ntz as updated_at
from
    {{ source('deel_mobility_stream', 'subscriptions') }}

{% endsnapshot %}
