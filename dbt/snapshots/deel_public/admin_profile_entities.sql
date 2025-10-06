{% snapshot deel_public__base_admin_profile_entities_snapshot %}

{{
  config(
    tags = ['daily'],
    target_schema = 'deel_public',
    unique_key = 'entity_role_profile_unique_key',
    strategy = 'check',
    check_cols = ['fivetran_deleted'],
    hard_deletes = 'invalidate'
  )
}}

    select
        *
    from
        {{ ref('base_deel_public__admin_profile_entities') }}

{% endsnapshot %}
