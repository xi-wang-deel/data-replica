-- base_api_calcom_deel__routing_forms

{{
  config(
    materialized = 'table',
    schema = 'calcom',
    tags = ['daily']
  )
}}

{% set field_mappings = {
    'work email': 'email',
    'what is your email address': 'email',
    'please input your phone number with the country code': 'phone number',
    'name': 'full name',
    'what are you interested in?': 'products of interest',
    'product interest': 'products of interest',
    'how many people work at your company?': 'company size',
    'country (location)': 'country',
    'where are you from?': 'country',
    'is there anything else you’d like us to know?': 'any other info you would like to share?',
    'other reasons (optional)': 'any other info you would like to share?',    
    'how can we help?': 'please select what your issue is related to'
} %}

with forms as (
    select * from {{ ref('stg_api_calcom_deel__routing_forms') }}
),

forms_flattened as (
    select
        f.*,
        ff.value:id::string as field_id,
        lower(nullif(ff.value:label::string, '')) as field_label,
        ff.value:options as field_options -- key-value pairs for multiselect questions
    from forms as f
    left join lateral flatten(input => form_fields) as ff
    where field_label is not null
),

fields_standardized as (
    select
        form_id,
        form_description,
        form_name,
        field_id,
        -- standardize field labels to be consistent across forms
        case
            {% for key, value in field_mappings.items() %}
            when field_label = '{{ key }}' then '{{ value }}'
            {% endfor %}
            else field_label
        end as field_label,
        field_options
    from forms_flattened
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['form_id', 'field_id']) }} as unique_key,
        form_id,
        field_id,
        form_description,
        form_name,
        replace(regexp_replace(field_label, '[^A-Za-z ]', ''), ' ', '_') as field_label,
        field_options
    from fields_standardized
)

select * from final
