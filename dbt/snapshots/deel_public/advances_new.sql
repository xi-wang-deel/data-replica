{% snapshot deel_public__advances_snapshot %}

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
        profileid,
        automationruleid,

        status,
        approvalrequiredreason,

        agreedat,
        pendingat,
        approvedat,
        settledat,
        declinedat,
        duedate,

        createdat,
        updatedat,

        _fivetran_deleted,
        _fivetran_synced
    from
        {{ source('deel_public', 'advances') }}
    where 1=2
)

select *
from final

{% endsnapshot %}
