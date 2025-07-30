{% snapshot deel_public__base_country_assignments_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_public',
    unique_key = 'country_role_profile_unique_key',
    strategy = 'check',
    check_cols = ['fivetran_deleted'],
    hard_deletes = 'invalidate'
  )
}}

    select
        *
    from
        {{ ref('base_deel_public__country_assignments') }}

{% endsnapshot %}