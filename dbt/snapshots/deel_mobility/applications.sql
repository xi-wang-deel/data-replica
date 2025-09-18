{% snapshot deel_mobility__applications_snapshot %} -- noqa: PRS

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_mobility',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_mobility_stream', 'applications'),
    except = ['CREATED_AT', 'MIGRATED_AT', 'UPDATED_AT']
    ) }},
    created_at::timestamp_ntz as created_at,
    migrated_at::timestamp_ntz as migrated_at,
    updated_at::timestamp_ntz as updated_at,
    cast(null as timestamptz) as deleted_at,
    _record_merged_at::timestamp_tz as _fivetran_synced,
    "_meta/op" = 'd' as _fivetran_deleted
from
    {{ source('deel_mobility_stream', 'applications') }}

{% endsnapshot %}
