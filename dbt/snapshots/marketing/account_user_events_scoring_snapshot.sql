-- account_user_events_scoring_snapshot

{% snapshot account_user_events_scoring_snapshot %} -- noqa

{{ config(
    target_schema = 'marketing',
    strategy = 'check',
    unique_key = 'unique_key',
    check_cols = 'all',
    tags = ['salesforce']
  )
}}

    select
        {{ dbt_utils.generate_surrogate_key(
            ['event_action', 'event_category', 'event_engagement_level']
        ) }} as unique_key,
        *
    from {{ ref('account_user_events_scoring') }}

{% endsnapshot %}
