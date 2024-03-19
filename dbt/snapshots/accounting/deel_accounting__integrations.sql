{% snapshot deel_accounting__integrations_snapshot %}

{{ config(
    tags = ['do_not_run'],
    target_schema = 'deel_accounting',
    unique_key = 'accounting_integration_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

-- DEPRECATED, WILL BE REMOVED

    select
        id as accounting_integration_id,
        -- serviceid as service_id, -- Removed in PG
        lower(type) as type,
        lower(status) as status,
        reference,
        legalentityreference,
        organizationreference,
        creatorreference,
        accesstoken as access_token,
        expiredat as expired_at,
        refreshtoken as refresh_token,
        refreshexpiredat as refresh_expired_at,
        data,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_accounting', 'integrations') }}
    where try_to_number(id) is not null

{% endsnapshot %}
