{% snapshot zoominfo_contacts_under_management %}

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
        ['"Email Address"', '"ZoomInfo Company ID"']
    ) }} as unique_key,
    *
from {{ source('zoominfo', 'contacts_under_management') }}
where "Email Address" is not null
-- Hacky solution until ZoomInfo tells us how we should filter to get the most recent + reliable rows
qualify row_number() over (partition by unique_key order by try_to_numeric("Contact Accuracy Score") desc) = 1

{% endsnapshot %}
