{% snapshot deel_public__organization_role_settings_snapshot %}

{{
  config(
    tags = ['daily'],
    target_schema = 'deel_public',
    strategy = 'check',
    check_cols=['is_2fa_enabled'],
    unique_key = 'id',
    invalidate_hard_deletes = True,
  )
}}

select * from {{ source('deel_public', 'organization_role_settings') }}

{% endsnapshot %}