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

{% set emails_blacklist = ('%@cal.%', '%@deel.%', '%@letsdeel.%', '%@lorem.%', '%@dasd.cdsad%', '%@totallyrealcompany.%', '%test%', '%usrname@gmail.com%', '%dafd@gmail.com%', '%@gamall.com%', '%@na.com%', '---private---', '%fake%')%}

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
        {{ dbt_utils.generate_surrogate_key(['email']) }} as email_id,
        {{ dbt_utils.generate_surrogate_key(['email', 'submitted_at::date']) }} as email_date_id
    from pivoted
    -- filter out dirty data
    where
        not coalesce(email, '') like any ({{ emails_blacklist }})
        and not coalesce(first_name, '') like any ('%test%', '%fake%')
        and not regexp_like(coalesce(first_name, ''), '[0-9]')
        and coalesce(lead_source, '') != 'in-app'
        /* Exclude routing form submissions that were not supposed to be submitted.
        There was a bug awhile back that allowed company size to be optional instead of required
        */
        and (coalesce(products_of_interest, '') = 'eor' and coalesce(company_size, '') = '') = false
)

select * from final
