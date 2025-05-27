-- int_calcom_routing_form_submissions

{{
  config(
    materialized = 'table',
    schema = 'ops',
    tags = ['daily']
  )
}}

{% set form_fields = dbt_utils.get_column_values(table = ref('base_api_calcom_deel__routing_forms'), column = 'field_label') %}

{% set pii_fields = ['email', 'phone_number', 'first_name', 'last_name', 'full_name'] %}

{% set emails_blacklist = ('%@cal.%', '%@deel.%', '%@letsdeel.%', '%@lorem.%', '%@dasd.cdsad%', '%@totallyrealcompany.%', '%test%', '%usrname@gmail.com%', '%dafd@gmail.com%', '%@gamall.com%', '%@na.com%', '---private---')%}

with responses as (
    select * from {{ ref('base_api_calcom_deel__routing_form_responses') }}
),

-- pivoting from long to wide format; responses to columns for easier joins and analysis
pivoted as (
    select
        form_submission_id,
        form_id,
        routed_to_booking_uid,
        form_name,
        submitted_at,
        {% for form_field in form_fields %} -- noqa
        max(case when field_label = '{{ form_field }}' then response end) as {{ form_field }} {% if not loop.last %},{% endif %} -- noqa
        {% endfor %} -- noqa
    from responses
    group by 1, 2, 3, 4, 5
),

final as (
    select
        * exclude({{ pii_fields | join(', ') }}),
        -- hash email to protect PII
        {{ dbt_utils.generate_surrogate_key(['email']) }} as email_id
    from pivoted
    -- filter out dirty data
    where
        not coalesce(email, '') like any ({{ emails_blacklist }})
        and coalesce(first_name || ' ' || last_name, '') not like '%test%'
        and not regexp_like(coalesce(first_name || ' ' || last_name, ''), '[0-9]')
)

select * from final
