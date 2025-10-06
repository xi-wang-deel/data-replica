-- int_product_activations

{{
    config(
        materialized = 'table',
        unique_key = 'organization_id',
        schema = 'core',
        tags = ['hourly']
    )
}}

{% set products = [
    'deel_hr',
    'deel_engage_performance',
    'deel_engage_surveys',
    'global_payroll',
    'deel_plugins',
    'deel_peo',
    'deel_engage_career',
    'deel_shield',
    'deel_engage_learning'
] %}

with product_activations as (
    select
        organization_id,
        lower(payload['product']::string) as product_activated,
        max(created_at)::timestamp_ntz as last_enabled_at
    from {{ ref('stg_deel_public__organization_events') }}
    where
        lower(event_type) = 'product_activation'
        and payload['activated']::boolean = true
    group by all
),

final as (
    select
        organization_id,
        {% for product in products %}
            {{ product }} is not null as is_{{ product }}_enabled,
        {% endfor %}
    {% for product in products %}
        {{ product }} as {{ product }}_last_enabled_at{% if not loop.last %},{% endif %}
    {% endfor %}
    from product_activations
        pivot (
            max(last_enabled_at) for product_activated in ('{{ products | join("', '") }}')
        ) as cols (organization_id, {{ products | join(", ") }})
)

select *
from final
