-- stg_deel_public__hris_automation_analytics.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'automation_analytics_id',
    tags = ['deel_hr', 'hourly']
) }}

select
    id as hris_automation_analytics_id,
    feature,
    key,
    value,
    value_type,
    entity_ref,
    entity_type,
    created_at::timestamp_tz as created_at,
    updated_at::timestamp_tz as updated_at
from {{ source('deel_public_stream', 'hris_automation_analytics') }}
where "_meta/op" != 'd'
