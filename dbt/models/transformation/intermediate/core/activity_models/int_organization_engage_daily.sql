-- int_organization_engage_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'core',
    tags = ['daily', 'core', 'engage']
  )
}}

-- TBA: deel_engage_survey
-- TBA: deel_question_bank
-- TBA: deel_learning_ai
{% set products = [
    'deel_engage_performance',
    'deel_engage_career',
    'deel_engage_learning'
] %}

with date_base as ( -- import date values for date spine
    select
        date,
        'hris_people_software' as business_unit,
        'eng' as primary_product_code
    from {{ ref('int_date') }}
    where date <= current_date()
),

-- QuestionBank and LearningAI can’t be used without some other Engage feature
-- e.g. if LearningAI is enabled there will always be an Learning activation record
engage_usage as (
    select
        organization_id,
        -- finding the earliest date when an organization activated a Deel Engage product
        -- it checks for events where 'event_type' is 'product_activation' and the 'activated' field in the payload is true
        min(iff(lower(event_type) = 'product_activation' and payload['activated']::boolean, created_at::date, null)) as engage_activation_date,
        -- finding the most recent date when an organization deactivated all Deel Engage subproducts, otherwise it defaults to the current date
        case
            when count(distinct case when payload['activated']::boolean = false then lower(payload['product']::string) end) = {{ products | length }}
                then max(case when lower(event_type) = 'product_activation' and not payload['activated']::boolean then created_at::date end)
            else current_date()
        end as engage_deactivation_date
    from {{ ref('stg_deel_public__organization_events') }}
    where
        lower(event_type) = 'product_activation'
        and lower(payload['product']::string) in ('{{ products | join("','") }}')
    group by organization_id
),

{% for product in products %}
    {{ product }}_product_events as (
        select
            organization_id,
            created_at::date as created_date,
            payload:activated::boolean as is_{{ product }}_activated
        from {{ ref('stg_deel_public__organization_events') }}
        where
            lower(event_type) = 'product_activation'
            and lower(payload:product::string) = '{{ product }}'
        qualify row_number() over (partition by organization_id, created_at::date order by created_at::date desc) = 1
    ),
{% endfor %}

joined as (
    select
        date_base.date as reporting_date,
        date_base.business_unit,
        date_base.primary_product_code,
        coalesce(engage_usage.organization_id::text, 'no_organization_attributed') as organization_id
    from date_base
        inner join engage_usage
            on date_base.date between engage_usage.engage_activation_date and engage_usage.engage_deactivation_date
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['joined.reporting_date',
             'joined.organization_id',
             'joined.business_unit',
             'joined.primary_product_code']
            ) }} as unique_key,
        {% for product in products %}
            coalesce(
                lag({{ product }}_product_events.is_{{ product }}_activated) ignore nulls
                    over (partition by joined.organization_id order by joined.reporting_date),
                false
            ) as is_{{ product }}_enabled,
        {% endfor %}
        joined.reporting_date,
        joined.business_unit,
        joined.primary_product_code,
        joined.organization_id
    from joined
        {% for product in products %}
            left join {{ product }}_product_events
                on
                    joined.organization_id = {{ product }}_product_events.organization_id
                    and joined.reporting_date = {{ product }}_product_events.created_date
        {% endfor %}
)

select * from final
