{% snapshot zoominfo_contacts_under_management %}

{{ config(
    tags = ['daily'],
    target_schema = 'zoominfo_deel',
    unique_key = 'unique_key',
    strategy = 'check',
    check_cols = 'all'
  )
}}

select
    {{ dbt_utils.generate_surrogate_key(
        ['"Email Address"', '"ZoomInfo Company ID"']
    ) }} as unique_key,
    *
from {{ source('zoominfo', 'contacts_under_management') }}

{% endsnapshot %}
