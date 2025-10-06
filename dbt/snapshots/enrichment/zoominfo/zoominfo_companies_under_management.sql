{% snapshot zoominfo_companies_under_management %}

{{ config(
    tags = ['daily'],
    target_schema = 'zoominfo_deel',
    unique_key = 'unique_key',
    strategy = 'timestamp',
    updated_at = '"Latest Exported Date"'
  )
}}

select
    {{ dbt_utils.generate_surrogate_key(
        ['"ZoomInfo Company ID"']
    ) }} as unique_key,
    *
from {{ source('zoominfo', 'companies_under_management') }}

{% endsnapshot %}
