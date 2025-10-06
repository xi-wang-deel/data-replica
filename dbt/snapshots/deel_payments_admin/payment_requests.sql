-- payment_requests.sql

{% snapshot deel_payments_admin__payment_requests_snapshot %}

{{ config(
    tags = ['hourly'],
    target_schema = 'deel_payments_admin',
    unique_key = 'request_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

with final as (
    select
        id as request_id,
        beneficiary_id,
        amount,
        currency,
        status,
        max_arrival_time,
        payroll_cycle_start,
        payroll_cycle_end,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        "_meta/op" = 'd' as _fivetran_deleted
    from
        {{ source('deel_payments_admin_stream', 'paymentrequests') }}
)

select *
from final

{% endsnapshot %}
